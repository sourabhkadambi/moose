//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#include "MyGen1CahnHilliard.h"

registerMooseObject("PhaseFieldApp", MyGen1CahnHilliard);

InputParameters
MyGen1CahnHilliard::validParams()
{
  InputParameters params = MyGen1CahnHilliardBase<Real>::validParams();
  params.addClassDescription("Cahn-Hilliard Kernel that uses a DerivativeMaterial Free Energy and "
                             "a scalar (isotropic) mobility");
  return params;
}

MyGen1CahnHilliard::MyGen1CahnHilliard(const InputParameters & parameters) : MyGen1CahnHilliardBase<Real>(parameters)
{
}
