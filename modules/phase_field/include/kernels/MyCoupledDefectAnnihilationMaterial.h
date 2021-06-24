#pragma once

#include "Kernel.h"
#include "JvarMapInterface.h"
#include "DerivativeMaterialInterface.h"

/**
 * Coupled anihilation reaction kernel for vacancies and interstitials.
 */
class MyCoupledDefectAnnihilationMaterial : public DerivativeMaterialInterface<JvarMapKernelInterface<Kernel>> // : public Kernel
{
public:
  static InputParameters validParams();

  MyCoupledDefectAnnihilationMaterial(const InputParameters & parameters);
  virtual void initialSetup();

protected:
  virtual Real computeQpResidual();
  virtual Real computeQpJacobian();
  virtual Real computeQpOffDiagJacobian(unsigned int jvar);

  ///@{ First reactant
  const VariableValue & _c;
  unsigned int _c_var;
  ///@}

  ///@{ Second reactant
  const VariableValue & _v;
  unsigned int _v_var;
  ///@}

  const Real _prefactor;

  // args?

  const MaterialProperty<Real> & _mask;

  VariableName _w_name; //std::string _w_name;
  /// name of the nonlinear variable (needed to retrieve the derivative material properties)
  VariableName _c_name;
  VariableName _v_name;

  /// derivative of the mask wrt the kernel's nonlinear variable
  const MaterialProperty<Real> & _dmaskdw;

  const MaterialProperty<Real> & _dmaskdc;
  const MaterialProperty<Real> & _dmaskdv;

  ///  Reaction rate derivatives w.r.t. other coupled variables
  std::vector<const MaterialProperty<Real> *> _dmaskdarg;
};
