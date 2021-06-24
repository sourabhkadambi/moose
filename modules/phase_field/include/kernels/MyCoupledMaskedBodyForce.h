//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#pragma once

#include "BodyForce.h"
#include "JvarMapInterface.h"
#include "DerivativeMaterialInterface.h"

// Forward Declarations
class Function;

/**
 * This kernel creates a body force that is modified by a mask defined
 * as a material. Common uses of this would be to turn off or change the
 * body force in certain regions of the mesh.
 */

class MyCoupledMaskedBodyForce : public DerivativeMaterialInterface<JvarMapKernelInterface<BodyForce>>
{
public:
  static InputParameters validParams();

  MyCoupledMaskedBodyForce(const InputParameters & parameters);
  virtual void initialSetup();

protected:
  virtual Real computeQpResidual();
  virtual Real computeQpJacobian();
  virtual Real computeQpOffDiagJacobian(unsigned int jvar);

  const MaterialProperty<Real> & _mask;

  /// name of the nonlinear variable (needed to retrieve the derivative material properties)
  // VariableName _u_name; // SBK 1

  /// is the kernel used in a coupled form?
  const bool _is_coupled; // SBK 2 (replaces SBK 1)

  std::string _v_name;
  // const VariableValue & _v;
  unsigned int _v_var; // SBK 2

  /// derivative of the mask wrt the kernel's nonlinear variable
  // const MaterialProperty<Real> & _dmaskdu; // SBK 1

  /// derivative of the mask wrt the kernel's nonlinear variable or coupled variable
  const MaterialProperty<Real> & _dmaskdv; // SBK 2

  ///  Reaction rate derivatives w.r.t. other coupled variables
  std::vector<const MaterialProperty<Real> *> _dmaskdarg;
};
