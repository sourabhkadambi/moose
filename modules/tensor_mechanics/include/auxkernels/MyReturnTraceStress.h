#pragma once

#include "AuxKernel.h"
#include "RankTwoTensor.h"

class MyReturnTraceStress;

/**
 * MyReturnTraceStress is designed to take the data in the RankTwoTensor material
 * property, for example stress, and output its trace.
 */

template <>
InputParameters validParams<MyReturnTraceStress>();

class MyReturnTraceStress : public AuxKernel
{
public:
  MyReturnTraceStress(const InputParameters & parameters);

protected:
  virtual Real computeValue();

private:
  const MaterialProperty<RankTwoTensor> & _tensor;

};
