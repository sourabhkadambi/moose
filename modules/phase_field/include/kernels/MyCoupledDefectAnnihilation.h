#pragma once

#include "Kernel.h"

/**
 * Coupled anihilation reaction kernel for vacancies and interstitials.
 */
class MyCoupledDefectAnnihilation : public Kernel
{
public:
  static InputParameters validParams();

  MyCoupledDefectAnnihilation(const InputParameters & parameters);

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
};
