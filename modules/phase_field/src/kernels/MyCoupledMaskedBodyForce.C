//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#include "MyCoupledMaskedBodyForce.h"
#include "Function.h"

registerMooseObject("PhaseFieldApp", MyCoupledMaskedBodyForce);

InputParameters
MyCoupledMaskedBodyForce::validParams()
{
  InputParameters params = BodyForce::validParams();
  params.addClassDescription("Kernel that defines a body force modified by a material mask");
  params.addParam<MaterialPropertyName>("mask", "Material property defining the mask");
  params.addCoupledVar("v",
                       "Set this to make v a coupled variable, otherwise it will use the "
                       "kernel's nonlinear variable for v"); // SBK 2
  params.addCoupledVar("args", "Vector of nonlinear variable arguments this object depends on");
  return params;
}

MyCoupledMaskedBodyForce::MyCoupledMaskedBodyForce(const InputParameters & parameters)
  : DerivativeMaterialInterface<JvarMapKernelInterface<BodyForce>>(parameters),
    _mask(getMaterialProperty<Real>("mask")),
    // _u_name(_var.name()), // SBK 1
    _is_coupled(isCoupled("v")), // SBK 2 (replaced SBK 1)
    _v_name(_is_coupled ? getVar("v", 0)->name() : _var.name()), // SBK 2
    // _v(_is_coupled ? coupledValue("v") : _u), // SBK 2 not needed ?
    _v_var(_is_coupled ? coupled("v") : _var.number()), // SBK 2
    // _dmaskdu(getMaterialPropertyDerivative<Real>("mask", _u_name)), // SBK 1
    _dmaskdv(getMaterialPropertyDerivative<Real>("mask", _v_name)),
    _dmaskdarg(_n_args)
{
  // Get derivatives of mask wrt coupled variables
  for (unsigned int i = 0; i < _n_args; ++i)
    _dmaskdarg[i] = &getMaterialPropertyDerivative<Real>("mask", i);
}

void
MyCoupledMaskedBodyForce::initialSetup()
{
  validateNonlinearCoupling<Real>("mask");
}

Real
MyCoupledMaskedBodyForce::computeQpResidual()
{
  return BodyForce::computeQpResidual() * _mask[_qp];
}

Real
MyCoupledMaskedBodyForce::computeQpJacobian()
{
  // return _dmaskdu[_qp] * BodyForce::computeQpResidual() * _phi[_j][_qp]; // SBK 1
  return _dmaskdv[_qp] * BodyForce::computeQpResidual() * _phi[_j][_qp]; // SBK 2
  // SBK note: BodyForce::computeQpResidual() = _test[_i][_qp] * -factor; // factor is scalar function
}

Real
MyCoupledMaskedBodyForce::computeQpOffDiagJacobian(unsigned int jvar)
{
  if ((jvar == _v_var) && _is_coupled)
    return _dmaskdv[_qp] * BodyForce::computeQpResidual() * _phi[_j][_qp]; // SBK 2

  const unsigned int cvar = mapJvarToCvar(jvar);
  return (*_dmaskdarg[cvar])[_qp] * BodyForce::computeQpResidual() * _phi[_j][_qp];
}
