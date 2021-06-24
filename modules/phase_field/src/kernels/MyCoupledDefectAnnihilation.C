/**********************************************************************/
/*                     DO NOT MODIFY THIS HEADER                      */
/* MAGPIE - Mesoscale Atomistic Glue Program for Integrated Execution */
/*                                                                    */
/*            Copyright 2017 Battelle Energy Alliance, LLC            */
/*                        ALL RIGHTS RESERVED                         */
/**********************************************************************/

#include "MyCoupledDefectAnnihilation.h"

registerMooseObject("PhaseFieldApp", MyCoupledDefectAnnihilation);

InputParameters
MyCoupledDefectAnnihilation::validParams()
{
  InputParameters params = Kernel::validParams();
  params.addClassDescription("Coupled annihilation rate kernel that is proportional to the product "
                             "of two coupled variables c and v.");
  params.addRequiredCoupledVar("c", "First defect concentration");
  params.addRequiredCoupledVar("v", "Other defect concentration");
  params.addParam<Real>("prefactor", 1.0, "Annihilation rate");
  return params;
}

MyCoupledDefectAnnihilation::MyCoupledDefectAnnihilation(const InputParameters & parameters)
  : Kernel(parameters),
    _c(coupledValue("c")),
    _c_var(coupled("c")),
    _v(coupledValue("v")),
    _v_var(coupled("v")),
    _prefactor(getParam<Real>("prefactor"))
{
}

Real
MyCoupledDefectAnnihilation::computeQpResidual()
{
  return _prefactor * _c[_qp] * _v[_qp] * _test[_i][_qp];
}

Real
MyCoupledDefectAnnihilation::computeQpJacobian()
{
  return 0.0;
}

Real
MyCoupledDefectAnnihilation::computeQpOffDiagJacobian(unsigned int jvar)
{
  if (jvar == _v_var)
    return _prefactor * _c[_qp] * _phi[_j][_qp] * _test[_i][_qp];

  if (jvar == _c_var)
    return _prefactor * _phi[_j][_qp] * _v[_qp] * _test[_i][_qp];

  return 0.0;
}
