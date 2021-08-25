//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#include "OneMinusSelfAux.h"

registerMooseObject("MooseApp", OneMinusSelfAux);

defineLegacyParams(OneMinusSelfAux);

InputParameters
OneMinusSelfAux::validParams()
{
  InputParameters params = AuxKernel::validParams();
  params.addClassDescription(
      "Returns the specified variable as an auxiliary variable with the same value.");
  params.addCoupledVar("v",
                       "Optional variable to take the value of. If omitted the value of the "
                       "`variable` itself is returned.");
  params.addParam<Real>("v0", 1.0, "Nominal value of coupled var to be conserved");
  return params;
}

OneMinusSelfAux::OneMinusSelfAux(const InputParameters & parameters)
  : AuxKernel(parameters), _v(isCoupled("v") ? coupledValue("v") : _u),
  _v0(getParam<Real>("v0"))
{
}

Real
OneMinusSelfAux::computeValue()
{
  return _v0 - _v[_qp];
}
