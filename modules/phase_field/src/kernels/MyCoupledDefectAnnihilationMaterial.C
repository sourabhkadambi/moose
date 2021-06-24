/**********************************************************************/
/*                     DO NOT MODIFY THIS HEADER                      */
/* MAGPIE - Mesoscale Atomistic Glue Program for Integrated Execution */
/*                                                                    */
/*            Copyright 2017 Battelle Energy Alliance, LLC            */
/*                        ALL RIGHTS RESERVED                         */
/**********************************************************************/

#include "MyCoupledDefectAnnihilationMaterial.h"

registerMooseObject("PhaseFieldApp", MyCoupledDefectAnnihilationMaterial);

InputParameters
MyCoupledDefectAnnihilationMaterial::validParams()
{
  InputParameters params = Kernel::validParams();// SBK debug check
  params.addClassDescription("Coupled annihilation rate kernel that is proportional to the product "
                             "of two coupled variables c and v, and masked by a material property");
  params.addRequiredCoupledVar("c", "First defect concentration");
  params.addRequiredCoupledVar("v", "Other defect concentration");
  params.addCoupledVar("args", "Vector of nonlinear variable arguments this object depends on");
  params.addParam<Real>("prefactor", 1.0, "Annihilation rate");
  params.addParam<MaterialPropertyName>("mask", "Material property defining the mask");
  return params;
}

MyCoupledDefectAnnihilationMaterial::MyCoupledDefectAnnihilationMaterial(const InputParameters & parameters)
  : DerivativeMaterialInterface<JvarMapKernelInterface<Kernel>>(parameters),
    _c(coupledValue("c")),
    _c_var(coupled("c")),
    _v(coupledValue("v")),
    _v_var(coupled("v")),
    _prefactor(getParam<Real>("prefactor")),
    _mask(getMaterialProperty<Real>("mask")),
    _w_name(_var.name()),
    _c_name(getVar("c", 0)->name()),
    _v_name(getVar("v", 0)->name()),
    _dmaskdw(getMaterialPropertyDerivative<Real>("mask", _w_name)),
    _dmaskdc(getMaterialPropertyDerivative<Real>("mask", _c_name)),
    _dmaskdv(getMaterialPropertyDerivative<Real>("mask", _v_name)),
    _dmaskdarg(_n_args)
{
  // Get derivatives of mask wrt coupled variables
  for (unsigned int i = 0; i < _n_args; ++i)
    _dmaskdarg[i] = &getMaterialPropertyDerivative<Real>("mask", i);
}

void
MyCoupledDefectAnnihilationMaterial::initialSetup()
{
  validateNonlinearCoupling<Real>("mask");
}

Real
MyCoupledDefectAnnihilationMaterial::computeQpResidual()
{
  return _prefactor * _mask[_qp] * _c[_qp] * _v[_qp] * _test[_i][_qp];
}

Real
MyCoupledDefectAnnihilationMaterial::computeQpJacobian()
{
  return _prefactor * _c[_qp] * _v[_qp] * _dmaskdw[_qp] * _phi[_j][_qp] * _test[_i][_qp];
}

Real
MyCoupledDefectAnnihilationMaterial::computeQpOffDiagJacobian(unsigned int jvar)
{
  if (jvar == _c_var)
    return _prefactor * _v[_qp] * (_mask[_qp] + _c[_qp] * _dmaskdc[_qp]) * _phi[_j][_qp] * _test[_i][_qp];

  if (jvar == _v_var)
    return _prefactor * _c[_qp] * (_mask[_qp] + _v[_qp] * _dmaskdv[_qp]) * _phi[_j][_qp] * _test[_i][_qp];

  //  for all other vars get the coupled variable jvar is referring to
  const unsigned int cvar = mapJvarToCvar(jvar);

  return (*_dmaskdarg[cvar])[_qp] * _prefactor * _v[_qp] * _c[_qp] * _phi[_j][_qp] * _test[_i][_qp];
}
