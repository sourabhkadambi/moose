//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#pragma once

// #include "JvarMapInterface.h" // My: these are defined in MyGen1CHBulk.h
// #include "DerivativeMaterialInterface.h"

#include "MyGen1CHBulk.h"

/**
 * MyGen1CahnHilliardBase implements the residual of the Cahn-Hilliard
 * equation in a general way that can be templated to a scalar or
 * tensor mobility.
 */
template <typename T>
class MyGen1CahnHilliardBase : public MyGen1CHBulk<T>
{
public:
  MyGen1CahnHilliardBase(const InputParameters & parameters);

  static InputParameters validParams();
  virtual void initialSetup();

protected:
  typedef typename MyGen1CHBulk<T>::PFFunctionType PFFunctionType;
  virtual RealGradient computeGradDFDCons(PFFunctionType type);
  virtual Real computeQpOffDiagJacobian(unsigned int jvar);
  // virtual Real computeQpCJacobian(); // My

  // Explicitly declare the use of the following members of the parent class
  // https://isocpp.org/wiki/faq/templates#nondependent-name-lookup-members
  using MyGen1CHBulk<T>::_M;
  using MyGen1CHBulk<T>::_i;
  using MyGen1CHBulk<T>::_j;
  using MyGen1CHBulk<T>::_qp;
  using MyGen1CHBulk<T>::_var;
  using MyGen1CHBulk<T>::_phi;
  using MyGen1CHBulk<T>::_grad_u;
  using MyGen1CHBulk<T>::_grad_phi;
  using MyGen1CHBulk<T>::_grad_test;
  using MyGen1CHBulk<T>::_coupled_moose_vars;
  using MyGen1CHBulk<T>::_subproblem;
  using MyGen1CHBulk<T>::_tid;
  using MyGen1CHBulk<T>::_v_var; // My
  using MyGen1CHBulk<T>::_grad_v; // My
  using MyGen1CHBulk<T>::_v_name;

//   /// My: is the kernel used in a coupled form?
//   const bool _is_coupled;
//   /// int label for the Concentration
//   unsigned int _v_var;
//   /// Gradient of the concentration
//   const VariableGradient & _grad_v;
//
// // My: from MatReaction.h
//   std::string _v_name;
//   const VariableValue & _v;

private:
  const unsigned int _nvar;
  std::vector<const MaterialProperty<Real> *> _second_derivatives;
  std::vector<const MaterialProperty<Real> *> _third_derivatives;
  std::vector<std::vector<const MaterialProperty<Real> *>> _third_cross_derivatives;
  std::vector<const VariableGradient *> _grad_vars;
};

template <typename T>
InputParameters
MyGen1CahnHilliardBase<T>::validParams()
{
  InputParameters params = MyGen1CHBulk<Real>::validParams();
  params.addClassDescription("Cahn-Hilliard Kernel that uses a DerivativeMaterial Free Energy");
  params.addRequiredParam<MaterialPropertyName>(
      "f_name", "Base name of the free energy function F defined in a DerivativeParsedMaterial");
  params.addCoupledVar("displacement_gradients",
                       "Vector of displacement gradient variables (see "
                       "Modules/PhaseField/DisplacementGradients "
                       "action)");
  // params.addCoupledVar("conc", "Deprecated! Use 'v' instead"); // My: from MatDiffusion.h
  // params.addCoupledVar("v",
  //                       "Coupled concentration variable for kernel to operate on; if this "
  //                       "is not specified, the kernel's nonlinear variable will be used as "
  //                       "usual"); // My
  return params;
}

template <typename T>
MyGen1CahnHilliardBase<T>::MyGen1CahnHilliardBase(const InputParameters & parameters)
  : MyGen1CHBulk<T>(parameters),
    _nvar(_coupled_moose_vars.size()),
    _second_derivatives(_nvar + 1),
    _third_derivatives(_nvar + 1),
    _third_cross_derivatives(_nvar),
    _grad_vars(_nvar + 1)
    // _is_coupled(isCoupled("v")),
    // _v_var(_is_coupled ? coupled("v") : (isCoupled("conc") ? coupled("conc") : _var.number())),
    // _grad_v(_is_coupled ? coupledGradient("v")
    //                     : (isCoupled("conc") ? coupledGradient("conc") : _grad_u))
    // _is_coupled(isCoupled("v")),     // My: from MatDiffusionBase.h or SplitCHWResBase.h
    // _v_var(_is_coupled ? coupled("v") : _var.number())),
    // _grad_v(_is_coupled ? coupledGradient("v") : _grad_u))  // _grad_v = _grad_u if v = u (direct)
{
  // derivatives w.r.t. and gradients of the kernel's coupled variable  // My
  // Most likely _var.name() is using the nonlinear var
  _second_derivatives[0] =
      &this->template getMaterialPropertyDerivative<Real>("f_name", _v_name, _v_name); // My
  _third_derivatives[0] = &this->template getMaterialPropertyDerivative<Real>(
      "f_name", _v_name, _v_name, _v_name); //My: Follows CoupledAllenCahn replaces _var.name()
  _grad_vars[0] = &(_grad_v); // should this be _grad_u or _grand_v?  // My: [0] is the kernel's coupled var _grad_v or actual var _grad_u

  // Iterate over all coupled 'args' variables - i.e. non v coupled vars //My
  for (unsigned int i = 0; i < _nvar; ++i)
  {
    const VariableName iname = _coupled_moose_vars[i]->name();
    if (iname == _v_name)
      this->paramError(
          "args", "The kernel's nonlinear or coupled variable should not be specified in the coupled `args` parameter."); //My

    _second_derivatives[i + 1] =
        &this->template getMaterialPropertyDerivative<Real>("f_name", _v_name, iname); // replace _var.name()
    _third_derivatives[i + 1] = &this->template getMaterialPropertyDerivative<Real>(
        "f_name", _v_name, _v_name, iname);

    _third_cross_derivatives[i].resize(_nvar);
    for (unsigned int j = 0; j < _nvar; ++j)
    {
      VariableName jname = _coupled_moose_vars[j]->name();
      _third_cross_derivatives[i][j] =
          &this->template getMaterialPropertyDerivative<Real>("f_name", _v_name, iname, jname); // replace _v_name
    }

    _grad_vars[i + 1] = &_subproblem.getStandardVariable(_tid, iname).gradSln();
  }
}

template <typename T>
void
MyGen1CahnHilliardBase<T>::initialSetup()
{
  /**
   * Check if both the non-linear as well as the auxiliary variables variables
   * are coupled. Derivatives with respect to both types of variables contribute
   * the residual.
   */
   this->template validateCoupling<Real>("f_name", _v_name); // My: needed?
  this->template validateCoupling<Real>("f_name", _var.name()); // needed?
  this->template validateDerivativeMaterialPropertyBase<Real>("f_name");
}

template <typename T>
RealGradient
MyGen1CahnHilliardBase<T>::computeGradDFDCons(PFFunctionType type)
{
  RealGradient res = 0.0;

  switch (type)
  {
    case MyGen1CHBulk<T>::Residual:
      for (unsigned int i = 0; i <= _nvar; ++i)
        res += (*_grad_vars[i])[_qp] * (*_second_derivatives[i])[_qp];
      return res;

    case MyGen1CHBulk<T>::Jacobian:
      res = _grad_phi[_j][_qp] * (*_second_derivatives[0])[_qp];
      for (unsigned int i = 0; i <= _nvar; ++i)
        res += _phi[_j][_qp] * (*_grad_vars[i])[_qp] * (*_third_derivatives[i])[_qp];
      return res;
  }

  mooseError("Internal error");
}

template <typename T>
Real
MyGen1CahnHilliardBase<T>::computeQpOffDiagJacobian(unsigned int jvar)
{
  // get the coupled variable jvar is referring to
  const unsigned int cvar = this->mapJvarToCvar(jvar);

  RealGradient J = _grad_v[_qp] * _phi[_j][_qp] * (*_third_derivatives[cvar + 1])[_qp] +
                   _grad_phi[_j][_qp] * (*_second_derivatives[cvar + 1])[_qp];

  for (unsigned int i = 0; i < _nvar; ++i)
    J += _phi[_j][_qp] * (*_grad_vars[i + 1])[_qp] * (*_third_cross_derivatives[i][cvar])[_qp];

  return MyGen1CHBulk<T>::computeQpOffDiagJacobian(jvar) + _M[_qp] * _grad_test[_i][_qp] * J;
}
