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

InputParameters
PolycrystalVoronoiVoidIC::actionParameters()
{
  InputParameters params = ::validParams<SmoothCircleBaseIC>();

  params.addRequiredParam<unsigned int>("op_num", "Number of order parameters");
  params.addRequiredParam<unsigned int>("grain_num", "Number of physical grains");
  params.addRequiredParam<unsigned int>("total_bub", "Number of total bub");
  params.addRequiredParam<Real>("radius", "Mean radius value for the circles");
  params.addRequiredParam<Real>("theta", "Semi-dihedral angle for GB voids");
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
  : SmoothCircleBaseIC(parameters),
    _structure_type(getParam<MooseEnum>("structure_type")),
    _op_num(getParam<unsigned int>("op_num")),
    _grain_num(getParam<unsigned int>("grain_num")),
    _total_bub(getParam<unsigned int>("total_bub")),
    _radius(getParam<Real>("radius")),
    _theta(getParam<Real>("theta")),
    _op_index(getParam<unsigned int>("op_index")),
    _columnar_3D(getParam<bool>("columnar_3D")),
    _poly_ic_uo(getUserObject<PolycrystalVoronoi>("polycrystal_ic_uo")),
    _file_name(getParam<FileName>("file_name"))
{
  if (_invalue < _outvalue)
    mooseError("PolycrystalVoronoiVoidIC requires that the voids be "
               "represented with invalue > outvalue");
  _random.seed(_tid, getParam<unsigned int>("rand_seed"));
}

void
PolycrystalVoronoiVoidIC::initialSetup()
{
  if (_op_num <= _op_index)
    mooseError("op_index is too large in CircleGrainVoidIC");

  // Obtain total number and centerpoints of the grains
  // _grain_num = _poly_ic_uo.getNumGrains();
  _centerpoints = _poly_ic_uo.getGrainCenters();

  // Call initial setup from SmoothCircleBaseIC to create _centers and _radii
  // for voids
  SmoothCircleBaseIC::initialSetup();
}

void
PolycrystalVoronoiVoidIC::computeCircleRadii()
{
  _radii.resize(_total_bub);

  for (unsigned int i = 0; i < _total_bub; i++)
  {
    _radii[i] = _radius;
    _radii[i] = std::max(_radii[i], 0.0);
  }
}

void
PolycrystalVoronoiVoidIC::computeCircleCenters()
{
  _centers.resize(_total_bub); // here _numbub = num gr

  for (unsigned int vp = 0; vp < _grain_num; ++vp)
  {
    _centers[vp] = _centerpoints[vp];
  }
  // This Code will place void center points on grain boundaries
  for (unsigned int vp = _grain_num; vp < _total_bub; ++vp)
  {
    // bool try_again;
    // unsigned int num_tries = 0;

    // do
    // {
    //   try_again = false;
    //   num_tries++;

    for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
    {
      _bottom_left(i) = _mesh.getMinInDimension(i);
      _top_right(i) = _mesh.getMaxInDimension(i);
    }
    _range = _top_right - _bottom_left;

    Point rand_point;

    for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
      rand_point(i) = _bottom_left(i) + _range(i) * _random.rand(_tid);

    std::vector<PolycrystalVoronoiVoidIC::DistancePoint> diff(_grain_num);

    for (unsigned int gr = 0; gr < _grain_num; ++gr)
    {
      diff[gr].d = _mesh.minPeriodicDistance(_var.number(), rand_point, _centerpoints[gr]);
      diff[gr].gr = gr;
    }

    std::sort(diff.begin(), diff.end(), _customLess);

    Point closest_point = _centerpoints[diff[0].gr];
    Point next_closest_point = _centerpoints[diff[1].gr];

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
    // for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
    //   lambda += (mid_rand_vector(i) * slope(i)) / slope_dot;

    Point unit_slope = slope / std::sqrt(slope_dot);
    Point unit_centers = diff_centerpoints / std::sqrt(diff_centerpoints * diff_centerpoints);

// From BubblesBicrystalIC
      // Real _theta = 80;
      Real rcurv = _radii[vp] / std::sin(_theta * libMesh::pi / 180.0); // add radius and inherit from SmoothCircleBaseIC
      Real rdisp = rcurv * std::cos(_theta * libMesh::pi / 180.0);
      // Real dist_p_center = _mesh.minPeriodicDistance(_var.number(), p, _centers[vp]);

    for (unsigned int i = 0; i < LIBMESH_DIM; ++i)
    {
        _bottom_left(i) = _mesh.getMinInDimension(i);
        _top_right(i) = _mesh.getMaxInDimension(i);

        lambda += (mid_rand_vector(i) * slope(i)) / slope_dot;
    }

        // _centers[vp] = midpoint + 2.0 * _radii[vp] * unit_centers; // unit_slope; // _centerpoints[vp];
        // _centers[vp] = slope * lambda + midpoint + rdisp * unit_centers;
        _centers[vp] = midpoint - rdisp * unit_centers;
      // }

      // Checking to see if points are in the domain ONLY WORKS FOR PERIODIC
      // for (unsigned int i = 0; i < LIBMESH_DIM; i++)
      //   if ((_centers[vp](i) > _top_right(i)) || (_centers[vp](i) < _bottom_left(i)))
      //     try_again = true;

    // } while (try_again == true);
  }
}

Real
PolycrystalVoronoiVoidIC::value(const Point & p)
{
  Real value = 0.0;

  // Determine value for voids
  Real void_value = SmoothCircleBaseIC::value(p); // This is where BubblesBicrystalIC concept needs to be used!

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
  RealGradient void_gradient = SmoothCircleBaseIC::gradient(p);

  // Order parameter assignment assumes zero gradient (sharp interface)
  switch (_structure_type)
  {
    case 1: // assigning gradient for voids
      gradient = void_gradient;
      break;
  }

  return gradient;
}
