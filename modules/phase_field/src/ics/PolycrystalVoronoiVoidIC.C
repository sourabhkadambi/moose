//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#include "PolycrystalVoronoiVoidIC.h"

// MOOSE includes
#include "MooseMesh.h"
#include "MooseVariable.h"
#include "DelimitedFileReader.h"
#include "GrainTrackerInterface.h"
#include "PolycrystalVoronoi.h"

// From SmoothCircleBaseIC
#include "libmesh/utility.h"

InputParameters
PolycrystalVoronoiVoidIC::actionParameters()
{
  InputParameters params = ::validParams<InitialCondition>();
// From SmoothCircleBaseIC::validParams()
  params.addRequiredParam<Real>("invalue", "The variable value inside the circle");
  params.addRequiredParam<Real>("outvalue", "The variable value outside the circle");
  params.addParam<Real>(
      "int_width", 0.0, "The interfacial width of the void surface.  Defaults to sharp interface");
  params.addParam<bool>("3D_spheres", true, "in 3D, whether the objects are spheres or columns");
  params.addParam<bool>("zero_gradient",
                        false,
                        "Set the gradient DOFs to zero. This can avoid "
                        "numerical problems with higher order shape "
                        "functions and overlapping circles.");
  params.addParam<unsigned int>("rand_seed", 12345, "Seed value for the random number generator");
  MooseEnum profileType("COS TANH", "COS");
  params.addParam<MooseEnum>(
      "profile", profileType, "Functional dependence for the interface profile");
// From MultiSmoothCircleIC::validParams()
  params.addRequiredParam<unsigned int>("numbub", "The number of bubbles to place");
  params.addRequiredParam<Real>("bubspac",
                                "minimum spacing of bubbles, measured from center to center");
  params.addParam<unsigned int>("numtries", 1000, "The number of tries");
  params.addRequiredParam<Real>("radius", "Mean radius value for the circles");
  params.addParam<Real>("radius_variation",
                        0.0,
                        "Plus or minus fraction of random variation in "
                        "the bubble radius for uniform, standard "
                        "deviation for normal");
  MooseEnum rand_options("uniform normal none", "none");
  params.addParam<MooseEnum>("radius_variation_type",
                             rand_options,
                             "Type of distribution that random circle radii will follow");
// From BubblesBicrystalIC
  params.addRequiredParam<Real>("contact_angle", "The contact angle of the bubble");
// From PolycrystalVoronoiVoidIC
  params.addRequiredParam<unsigned int>("op_num", "Number of order parameters");
  params.addParam<bool>(
      "columnar_3D", false, "3D microstructure will be columnar in the z-direction?");
  return params;
}

registerMooseObject("PhaseFieldApp", PolycrystalVoronoiVoidIC);

InputParameters
PolycrystalVoronoiVoidIC::validParams()
{
  InputParameters params = PolycrystalVoronoiVoidIC::actionParameters();
  MooseEnum structure_options("grains voids");
  params.addRequiredParam<MooseEnum>("structure_type",
                                     structure_options,
                                     "Which structure type is being initialized, grains or voids");
  params.addParam<unsigned int>("op_index",
                                0,
                                "The index for the current "
                                "order parameter, not needed if "
                                "structure_type = voids");
  params.addRequiredParam<UserObjectName>(
      "polycrystal_ic_uo", "UserObject for obtaining the polycrystal grain structure.");
  params.addParam<FileName>(
      "file_name",
      "",
      "File containing grain centroids, if file_name is provided, the centroids "
      "from the file will be used.");
  return params;
}

PolycrystalVoronoiVoidIC::PolycrystalVoronoiVoidIC(const InputParameters & parameters)
  : InitialCondition(parameters),
// From SmoothCircleBaseIC
  _mesh(_fe_problem.mesh()),
  _invalue(parameters.get<Real>("invalue")),
  _outvalue(parameters.get<Real>("outvalue")),
  _int_width(parameters.get<Real>("int_width")),
  _3D_spheres(parameters.get<bool>("3D_spheres")),
  _zero_gradient(parameters.get<bool>("zero_gradient")),
  _num_dim(_3D_spheres ? 3 : 2),
  _profile(getParam<MooseEnum>("profile").getEnum<ProfileType>()),
// From MultiSmoothCircleIC
  _numbub(getParam<unsigned int>("numbub")),
  _bubspac(getParam<Real>("bubspac")),
  _max_num_tries(getParam<unsigned int>("numtries")),
  _radius(getParam<Real>("radius")),
  _radius_variation(getParam<Real>("radius_variation")),
  _radius_variation_type(getParam<MooseEnum>("radius_variation_type")),
// From BubblesBicrystalIC
  _theta(getParam<Real>("contact_angle")),
// From PolycrystalVoronoiVoidIC
  _structure_type(getParam<MooseEnum>("structure_type")),
  _op_num(getParam<unsigned int>("op_num")),
  _op_index(getParam<unsigned int>("op_index")),
  _columnar_3D(getParam<bool>("columnar_3D")),
  _poly_ic_uo(getUserObject<PolycrystalVoronoi>("polycrystal_ic_uo")),
  _file_name(getParam<FileName>("file_name"))
{
// From SmoothCircleBaseIC
  _random.seed(_tid, getParam<unsigned int>("rand_seed"));

  if (_int_width <= 0.0 && _profile == ProfileType::TANH)
    paramError("int_width",
               "Interface width has to be strictly positive for the hyperbolic tangent profile");
// From PolycrystalVoronoiVoidIC
  if (_invalue < _outvalue)
    mooseError("PolycrystalVoronoiVoidIC requires that the voids be "
               "represented with invalue > outvalue");
  if (_numbub == 0)
    mooseError("PolycrystalVoronoiVoidIC requires numbub > 0. If you want no voids to "
               "be "
               "represented, use invalue = outvalue. In general, you should use "
               "PolycrystalVoronoi to represent Voronoi grain structures without "
               "voids.");
}

void
PolycrystalVoronoiVoidIC::initialSetup()
{
// From PolycrystalVoronoiVoidIC:
  if (_op_num <= _op_index)
               mooseError("op_index is too large in CircleGrainVoidIC");
  // Obtain total number and centerpoints of the grains
  _grain_num = _poly_ic_uo.getNumGrains();
  _centerpoints = _poly_ic_uo.getGrainCenters();

  // From MultiSmoothCircleIC:
    // Set up domain bounds with mesh tools
    for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
    {
      _bottom_left(i) = _mesh.getMinInDimension(i);
      _top_right(i) = _mesh.getMaxInDimension(i);
    }
    _range = _top_right - _bottom_left;

    // a variation is provided, but the type is set to 'none'
    if (_radius_variation > 0.0 && _radius_variation_type == 2)
      mooseError("If radius_variation > 0.0, you must pass in a radius_variation_type in "
                 "MultiSmoothCircleIC");

// From SmoothCircleBaseIC:
  // Compute radii and centers and initialize vector sizes
  computeCircleRadii(); // just creates vector _radii that can be queried
  computeCircleCenters();// just creates vector _centers that can be queried

  //SBK concept:
  // computeDisplacedCircleCenters();

  // SBK concept: close - found better
  // computeClosestGrainCenters();

  if (_numbub != _radii.size()) // SBK modified _centers.size() to _numbub
    mooseError("_center and _radii vectors are not the same size in the Circle IC");

  if (_numbub < 1) // SBK mod: as above
    mooseError("_center and _radii were not initialized in the Circle IC");
}

// from MultiSmoothCircleIC::computeCircleRadii(), overrides SmoothCircleBaseIC::computeCircleRadii()
void
PolycrystalVoronoiVoidIC::computeCircleRadii()
{
  _radii.resize(_numbub);

  for (unsigned int i = 0; i < _numbub; i++)
  {
    // Vary bubble radius
    switch (_radius_variation_type)
    {
      case 0: // Uniform distribution
        _radii[i] = _radius * (1.0 + (1.0 - 2.0 * _random.rand(_tid)) * _radius_variation);
        break;
      case 1: // Normal distribution
        _radii[i] = _random.randNormal(_tid, _radius, _radius_variation);
        break;
      case 2: // No variation
        _radii[i] = _radius;
    }

    _radii[i] = std::max(_radii[i], 0.0);
  }
}

// overrides MultiSmoothCircleIC::computeCircleCenters
void
PolycrystalVoronoiVoidIC::computeCircleCenters()
{
  _centers.resize(_numbub);
  // SBK concept;
  _closest_points.resize(_numbub);
  _next_closest_points.resize(_numbub);
  _pulled_centers.resize(_numbub);
  _pushed_centers.resize(_numbub);

  // This Code will place void center points on grain boundaries
  for (unsigned int vp = 0; vp < _numbub; ++vp)
  {
    bool try_again;
    unsigned int num_tries = 0;

    do
    {
      try_again = false;
      num_tries++;

      if (num_tries > _max_num_tries)
        mooseError("Too many tries of assigning void centers in "
                   "PolycrystalVoronoiVoidIC");

      Point rand_point;

      for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
        rand_point(i) = _bottom_left(i) + _range(i) * _random.rand(_tid);

      // Allow the vectors to be sorted based on their distance from the
      // rand_point
      std::vector<PolycrystalVoronoiVoidIC::DistancePoint> diff(_grain_num);

      for (unsigned int gr = 0; gr < _grain_num; ++gr)
      {
        diff[gr].d = _mesh.minPeriodicDistance(_var.number(), rand_point, _centerpoints[gr]);
        diff[gr].gr = gr;
      }

      std::sort(diff.begin(), diff.end(), _customLess);

      Point closest_point = _centerpoints[diff[0].gr];
      Point next_closest_point = _centerpoints[diff[1].gr];

      //SBK concept:
      _closest_points[vp] = closest_point;
      _next_closest_points[vp] = next_closest_point;

      // Find Slope of Line in the plane orthogonal to the diff_centerpoint
      // vector
      Point diff_centerpoints =
          _mesh.minPeriodicVector(_var.number(), closest_point, next_closest_point);
      Point diff_rand_center = _mesh.minPeriodicVector(_var.number(), closest_point, rand_point);
      Point normal_vector = diff_centerpoints.cross(diff_rand_center);
      Point slope = normal_vector.cross(diff_centerpoints);

      // Midpoint position vector between two center points
      Point midpoint = closest_point + (0.5 * diff_centerpoints);

      // Solve for the scalar multiplier solution on the line
      Real lambda = 0;
      Point mid_rand_vector = _mesh.minPeriodicVector(_var.number(), midpoint, rand_point);

      Real slope_dot = slope * slope;
      mooseAssert(slope_dot > 0, "The dot product of slope with itself is zero");
      for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
        lambda += (mid_rand_vector(i) * slope(i)) / slope_dot;

// ********* This is modified in value() using code from BubblesBicrystalIC Code
      // Assigning points to vector
      _centers[vp] = slope * lambda + midpoint;

      Point unit_slope = slope / std::sqrt(slope_dot);
      Point unit_centerline = diff_centerpoints / std::sqrt(diff_centerpoints * diff_centerpoints);

      // Real rcurv = _radii[vp] / std::sin(_theta * libMesh::pi / 180.0); // add radius and inherit from SmoothCircleBaseIC
      Real rdisp = _radii[vp] * std::cos(_theta * libMesh::pi / 180.0);
      // Real dist_p_center = _mesh.minPeriodicDistance(_var.number(), p, _centers[vp]);

      // _pulled_centers[vp] = midpoint + rdisp * unit_centerline;
      // _pushed_centers[vp] = midpoint - rdisp * unit_centerline;
      _pulled_centers[vp] = _centers[vp] + rdisp * unit_centerline;
      _pushed_centers[vp] = _centers[vp] - rdisp * unit_centerline;

      // Checking to see if points are in the domain ONLY WORKS FOR PERIODIC
      for (unsigned int i = 0; i < LIBMESH_DIM; i++)
        if ((_centers[vp](i) > _top_right(i)) || (_centers[vp](i) < _bottom_left(i)))
          try_again = true;

      for (unsigned int i = 0; i < vp; ++i)
      {
        Real dist = _mesh.minPeriodicDistance(_var.number(), _centers[vp], _centers[i]);

        if (dist < _bubspac)
          try_again = true;
      }

      // Two algorithms are available for screening bubbles falling in grain
      // interior. They produce
      // nearly identical results.
      // Here only one is listed. The other one is available upon request.

      // Use circle center for checking whether voids are at GBs
      if (try_again == false)
      {
        Real min_rij_1, min_rij_2, rij, rij_diff_tol;

        min_rij_1 = _range.norm();
        min_rij_2 = _range.norm();

        rij_diff_tol = 0.1 * _radius; // SBK mod

        for (unsigned int gr = 0; gr < _grain_num; ++gr)
        {
          rij = _mesh.minPeriodicDistance(_var.number(), _centers[vp], _centerpoints[gr]);

          if (rij < min_rij_1)
          {
            min_rij_2 = min_rij_1;
            min_rij_1 = rij;
          }
          else if (rij < min_rij_2)
            min_rij_2 = rij;
        }

        if (std::abs(min_rij_1 - min_rij_2) > rij_diff_tol)
          try_again = true;
      }

    } while (try_again == true);
  }
}

// overrides MultiSmoothCircleIC::value()
Real
PolycrystalVoronoiVoidIC::value(const Point & p)
{
// // From BubblesBicrystalIC
//   Real rcurv = _radius / std::sin(_theta * libMesh::pi / 180.0); // add radius and inherit from SmoothCircleBaseIC
//   Real rdisp = rcurv * std::cos(_theta * libMesh::pi / 180.0);
//   // Real dist_p_center = _mesh.minPeriodicDistance(_var.number(), p, _centers[vp]);
//   // Allow the vectors to be sorted based on their distance from the
//   // rand_point
//   std::vector<PolycrystalVoronoiVoidIC::DistancePoint> diff(_grain_num);
//
//   for (unsigned int gr = 0; gr < _grain_num; ++gr)
//   {
//     diff[gr].d = _mesh.minPeriodicDistance(_var.number(), p, _centerpoints[gr]);
//     diff[gr].gr = gr;
//   }
//
//   std::sort(diff.begin(), diff.end(), _customLess);
//
//   Point closest_point = _centerpoints[diff[0].gr];
//   Point next_closest_point = _centerpoints[diff[1].gr];
//   Point grcenters = _mesh.minPeriodicVector(_var.number(), closest_point, next_closest_point);
//   Point unit_grcenters = grcenters / std::sqrt(grcenters * grcenters);
//
//   Real dist_p_closest = _mesh.minPeriodicDistance(_var.number(), p, closest_point);
//   Real dist_p_nextclosest = _mesh.minPeriodicDistance(_var.number(), p, next_closest_point);

// From PolycrystalVoronoiVoidIC
  Real value = 0.0;

  Real void_value = _outvalue; // SBK modified from value to void_value
  Real val2 = 0.0;

  for (unsigned int vp = 0; vp < _numbub && void_value != _invalue; ++vp) // SBK mod
  {
// SBK concept:
    // vp_index = vp;
// ******* From BubblesBicrystalIC
    // if (dist_p_closest < dist_p_nextclosest)
    //    _centers[vp] = _centers[vp] + rdisp * unit_grcenters; // slope * lambda + midpoint + rdisp;
    // if (dist_p_closest > dist_p_nextclosest)
    //    _centers[vp] = _centers[vp] - rdisp * unit_grcenters; // slope * lambda + midpoint - rdisp;

// **************************
    val2 = computeCircleValue(p, vp); // _centers[vp], _radii[vp]);
    if ((val2 > void_value && _invalue > _outvalue) || (val2 < void_value && _outvalue > _invalue))
      void_value = val2;
  }

// From PolycrystalVoronoiVoidIC
  // Determine value for grains
  Real grain_value = _poly_ic_uo.getVariableValue(_op_index, p);

  switch (_structure_type)
  {
    case 0:                 // assigning values for grains (order parameters)
      if (grain_value == 0) // Not in this grain
        value = grain_value;
      else                             // in this grain, but might be in a void
          if (void_value == _outvalue) // Not in a void
        value = grain_value;
      else if (void_value > _outvalue && void_value < _invalue) // On void interface
        value = grain_value * (_invalue - void_value) / (_invalue - _outvalue);
      else if (void_value == _invalue) // In a void, so op = 0
        value = 0.0;
      break;

    case 1: // assigning values for voids (concentration)
      value = void_value;
      break;
  }

  return value;
}

RealGradient
PolycrystalVoronoiVoidIC::gradient(const Point & p)
{
  RealGradient gradient;
  // RealGradient void_gradient = InitialCondition::gradient(p);

// From SmoothCircleBaseIC:
  if (_zero_gradient)
    return 0.0;

  RealGradient void_gradient = 0.0; // SBK modified from gradient to void_gradient
  Real value = _outvalue;
  Real val2 = 0.0;

  for (unsigned int vp = 0; vp < _numbub; ++vp)
  {
    val2 = computeCircleValue(p, vp); // _centers[vp], _radii[vp]);
    if ((val2 > value && _invalue > _outvalue) || (val2 < value && _outvalue > _invalue))
    {
      value = val2;
      void_gradient = computeCircleGradient(p, vp); //  _centers[vp], _radii[vp]); // SBK mod: void_gradient
    }
  }

// From PolycrystalVoronoiVoidIC
  // Order parameter assignment assumes zero gradient (sharp interface)
  switch (_structure_type)
  {
    case 1: // assigning gradient for voids
      gradient = void_gradient;
      break;
  }

  return gradient;
}

// from SmoothCircleBaseIC: Modified from BubblesBicrystalIC
// This does point value for voids. Not grain op
Real
PolycrystalVoronoiVoidIC::computeCircleValue(const Point & p, unsigned int & vp_index) // const Point & center, const Real & radius)
{
  // SBK concept:
  unsigned int l_vp = vp_index;
  Point l_center = _centers[l_vp]; // center; // from _centers[vp]
  Point l_p = p;
// SBK concept:
  Point l_pulled = _pulled_centers[l_vp];
  Point l_pushed = _pushed_centers[l_vp];
  Point l_closest = _closest_points[l_vp];
  Point l_next_closest = _next_closest_points[l_vp];
  Real l_radius = _radii[l_vp];

  if (!_3D_spheres) // Create 3D cylinders instead of spheres
  {
    l_p(2) = 0.0;
    l_center(2) = 0.0;
  }
  // Compute the distance between the current point and the center
  // Real dist = _mesh.minPeriodicDistance(_var.number(), l_p, l_center);
// SBK concept:
  Real dist_p_pulled = _mesh.minPeriodicDistance(_var.number(), l_p, l_pulled);
  Real dist_p_pushed = _mesh.minPeriodicDistance(_var.number(), l_p, l_pushed);
  // Above does this: Real dist_p_center = _mesh.minPeriodicDistance(_var.number(), p, _centers[vp]);
// SBK concept:
  Real dist_p_closest = _mesh.minPeriodicDistance(_var.number(), l_p, l_closest);
  Real dist_p_next_closest = _mesh.minPeriodicDistance(_var.number(), l_p, l_next_closest);
// From BubblesBicrystalIC
  // Real rcurv = radius / std::sin(_theta * libMesh::pi / 180.0); // add radius and inherit from SmoothCircleBaseIC
  // Real rdisp = rcurv * std::cos(_theta * libMesh::pi / 180.0);
  // Real local_radius = rcurv + _int_width / 2.0;

// PolycrystalVoronoiVoidIC modified w/ BubblesBicrystalIC - rcurv, local_radius
  switch (_profile)
  {
    case ProfileType::COS:
    {
      // Return value
      Real value = _outvalue; // Outside circle

      if (dist_p_closest < dist_p_next_closest)
      {
        if (dist_p_pulled <= l_radius) // Inside circle // dist <= radius - _int_width / 2.0
          value = _invalue;
        else if (dist_p_pulled < l_radius + _int_width) // Smooth interface // dist < radius + _int_width / 2.0
        {
          Real int_pos = (dist_p_pulled - l_radius) / _int_width;
          value = _outvalue + (_invalue - _outvalue) * (1.0 + std::cos(int_pos * libMesh::pi)) / 2.0;
        }
        // return value;
      }
      else if (dist_p_closest > dist_p_next_closest)
      {
        if (dist_p_pushed <= l_radius) // Inside circle // dist <= radius - _int_width / 2.0
          value = _invalue;
        else if (dist_p_pushed < l_radius + _int_width) // Smooth interface // dist < radius + _int_width / 2.0
        {
          Real int_pos = (dist_p_pushed - l_radius) / _int_width;
          value = _outvalue + (_invalue - _outvalue) * (1.0 + std::cos(int_pos * libMesh::pi)) / 2.0;
        }
        // return value;
      }
      return value;

      // if (dist <= radius) // Inside circle // dist <= radius - _int_width / 2.0
      //   value = _invalue;
      // else if (dist < radius + _int_width) // Smooth interface // dist < radius + _int_width / 2.0
      // {
      //   Real int_pos = (dist - radius + _int_width / 2.0) / _int_width;
      //   value = _outvalue + (_invalue - _outvalue) * (1.0 + std::cos(int_pos * libMesh::pi)) / 2.0;
      // }
      // return value;
    }

    case ProfileType::TANH:
    {
      if (dist_p_closest < dist_p_next_closest)
      {
        return (_invalue - _outvalue) * 0.5 * (std::tanh(2.0 * (l_radius + _int_width / 2.0 - dist_p_pulled) / _int_width) + 1.0) +
              _outvalue;
      }
      else if (dist_p_closest > dist_p_next_closest)
      {
        return (_invalue - _outvalue) * 0.5 * (std::tanh(2.0 * (l_radius + _int_width / 2.0 - dist_p_pushed) / _int_width) + 1.0) +
                _outvalue;
      }
    }

    default:
      mooseError("Internal error.");
  }
}

// from SmoothCircleBaseIC. SBK modified from BubblesBicrystalIC
RealGradient
PolycrystalVoronoiVoidIC::computeCircleGradient(const Point & p, unsigned int & vp_index)
                                          // const Point & center,
                                          // const Real & radius)
{
  // Point l_center = center;
  // Point l_p = p;
  // SBK concept:
  unsigned int l_vp = vp_index;
  Point l_center = _centers[l_vp]; // center; // from _centers[vp]
  Point l_p = p;
// SBK concept:
  Point l_pulled = _pulled_centers[l_vp];
  Point l_pushed = _pushed_centers[l_vp];
  Point l_closest = _closest_points[l_vp];
  Point l_next_closest = _next_closest_points[l_vp];
  Real l_radius = _radii[l_vp];

  if (!_3D_spheres) // Create 3D cylinders instead of spheres
  {
    l_p(2) = 0.0;
    l_center(2) = 0.0;
  }
  // Compute the distance between the current point and the center
  // Real dist = _mesh.minPeriodicDistance(_var.number(), l_p, l_center);
  // SBK concept:
  Real dist_p_pulled = _mesh.minPeriodicDistance(_var.number(), l_p, l_pulled);
  Real dist_p_pushed = _mesh.minPeriodicDistance(_var.number(), l_p, l_pushed);
  // Above does this: Real dist_p_center = _mesh.minPeriodicDistance(_var.number(), p, _centers[vp]);
  // SBK concept:
  Real dist_p_closest = _mesh.minPeriodicDistance(_var.number(), l_p, l_closest);
  Real dist_p_next_closest = _mesh.minPeriodicDistance(_var.number(), l_p, l_next_closest);

// From BubblesBicrystalIC
  // Real rcurv = radius / std::sin(_theta * libMesh::pi / 180.0); // add radius and inherit from SmoothCircleBaseIC
  // Real rdisp = rcurv * std::cos(_theta * libMesh::pi / 180.0);
  // Real local_radius = rcurv + _int_width / 2.0;

// From PolycrystalVoronoiVoidIC, modified from BubblesBicrystalIC - rcurv, local_radius
  // early return if we are probing the center of the circle
  // if (dist == 0.0)
  //   return 0.0;

  if ((dist_p_closest < dist_p_next_closest && dist_p_pulled == 0.0) ||
      (dist_p_closest > dist_p_next_closest && dist_p_pushed == 0.0))
    return 0.0;

  Real DvalueDr = 0.0;
  switch (_profile)
  {
    case ProfileType::COS:
    {
      if (dist_p_closest < dist_p_next_closest)
      {
        if (dist_p_pulled < l_radius + _int_width && dist_p_pulled >= l_radius) // dist < radius + _int_width / 2.0 && dist > radius - _int_width / 2.0
        {
          const Real int_pos = (dist_p_pulled - l_radius) / _int_width; // (dist - radius + _int_width / 2.0) / _int_width;
          const Real Dint_posDr = 1.0 / _int_width;
          DvalueDr = Dint_posDr * (_invalue - _outvalue) *
                    (-std::sin(int_pos * libMesh::pi) * libMesh::pi) / 2.0;
        }
      }
      else if (dist_p_closest > dist_p_next_closest)
      {
        if (dist_p_pushed < l_radius + _int_width && dist_p_pushed >= l_radius) // dist < radius + _int_width / 2.0 && dist > radius - _int_width / 2.0
        {
          const Real int_pos = (dist_p_pushed - l_radius) / _int_width; // (dist - radius + _int_width / 2.0) / _int_width;
          const Real Dint_posDr = 1.0 / _int_width;
          DvalueDr = Dint_posDr * (_invalue - _outvalue) *
                    (-std::sin(int_pos * libMesh::pi) * libMesh::pi) / 2.0;
        }
      }

      return _mesh.minPeriodicVector(_var.number(), l_center, l_p) * (DvalueDr / dist_p_pushed);
    }

    case ProfileType::TANH:
    {
      if (dist_p_closest < dist_p_next_closest)
      {
        DvalueDr = -(_invalue - _outvalue) * 0.5 / _int_width * libMesh::pi *
                  (1.0 - Utility::pow<2>(std::tanh(4.0 * (l_radius + _int_width / 2.0 - dist_p_pulled) / _int_width)));
      }
      if (dist_p_closest > dist_p_next_closest)
      {
        DvalueDr = -(_invalue - _outvalue) * 0.5 / _int_width * libMesh::pi *
                  (1.0 - Utility::pow<2>(std::tanh(4.0 * (l_radius + _int_width / 2.0 - dist_p_pushed) / _int_width)));
      }
      return _mesh.minPeriodicVector(_var.number(), l_center, l_p) * (DvalueDr / dist_p_pushed);
    }

    default:
      mooseError("Internal error.");
  }

  // return _mesh.minPeriodicVector(_var.number(), l_center, l_p) * (DvalueDr / dist);
}
