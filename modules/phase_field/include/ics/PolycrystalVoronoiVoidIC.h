//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#pragma once

#include "InitialCondition.h"
#include "MooseRandom.h"
#include "PolycrystalICTools.h"

// Forward Declarationsc
class GrainTrackerInterface;
class PolycrystalVoronoi;

/**
 * PolycrystalVoronoiVoidIC initializes either grain or void values for a
 * voronoi tesselation with voids distributed along the grain boundaries.
 */
class PolycrystalVoronoiVoidIC : public InitialCondition
{
public:
  static InputParameters validParams();
  static InputParameters actionParameters();

  PolycrystalVoronoiVoidIC(const InputParameters & parameters);
// Public in SmoothCircleBaseIC, but need not be here
  virtual Real value(const Point & p);
  virtual RealGradient gradient(const Point & p);

  virtual void initialSetup();

protected:
// moved from public
  // virtual Real value(const Point & p);
  // virtual RealGradient gradient(const Point & p);
  //
  // virtual void initialSetup();
// From SmoothCircleBaseIC.h
// SBK concept
  virtual Real computeCircleValue(const Point & p, unsigned int & vp_index); // const Point & center, const Real & radius);
  virtual RealGradient
  computeCircleGradient(const Point & p, unsigned int & vp_index); // const Point & center, const Real & radius);

  virtual void computeCircleRadii(); // = 0;
  virtual void computeCircleCenters(); // = 0;

  MooseMesh & _mesh;

  Real _invalue;
  Real _outvalue;
  Real _int_width;
  bool _3D_spheres;
  bool _zero_gradient;

  unsigned int _num_dim;

  std::vector<Point> _centers;
  std::vector<Real> _radii;
  // SBK concept:
  std::vector<Point> _closest_points;
  std::vector<Point> _next_closest_points;
  std::vector<Point> _pulled_centers;
  std::vector<Point> _pushed_centers;

  // unsigned int vp_index;

  enum class ProfileType
  {
    COS,
    TANH
  } _profile;

  MooseRandom _random;
// From MultiSmoothCircleIC.h
  const unsigned int _numbub;
  const Real _bubspac;

  const unsigned int _max_num_tries;

  const Real _radius;
  const Real _radius_variation;
  const MooseEnum _radius_variation_type;

  Point _bottom_left;
  Point _top_right;
  Point _range;

// From BubblesBicrystalIC
  const Real _theta;

// From PolycrystalVoronoiVoidIC.h
  const MooseEnum _structure_type;

  const unsigned int _op_num;
  const unsigned int _op_index;

  const bool _columnar_3D;

  const PolycrystalVoronoi & _poly_ic_uo;

  const FileName _file_name;

// Remove these overrides since they are now declared above
  // virtual void computeCircleRadii() override;
  // virtual void computeCircleCenters() override;

  // virtual Real value(const Point & p) override;
  // virtual RealGradient gradient(const Point & p) override;

  unsigned int _grain_num;
  std::vector<Point> _centerpoints;

  /// Type for distance and point
  struct DistancePoint
  {
    Real d;
    unsigned int gr;
  };

  /// Sorts the temp_centerpoints into order of magnitude
  struct DistancePointComparator
  {
    bool operator()(const DistancePoint & a, const DistancePoint & b) { return a.d < b.d; }
  } _customLess;
};
