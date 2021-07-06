#include "MyReturnTraceStress.h"
#include "RankTwoScalarTools.h"

registerMooseObject("TensorMechanicsApp", MyReturnTraceStress);

template <>
InputParameters
validParams<MyReturnTraceStress>()
{
  InputParameters params = validParams<AuxKernel>();
  params.addClassDescription("Access trace of the stress tensor or any other rank two tensor");
  params.addRequiredParam<MaterialPropertyName>("rank_two_tensor",
                                                "The rank two material tensor name");
  return params;
}

MyReturnTraceStress::MyReturnTraceStress(const InputParameters & parameters)
  : AuxKernel(parameters),
    _tensor(getMaterialProperty<RankTwoTensor>("rank_two_tensor"))
{
}

Real
MyReturnTraceStress::computeValue()
{
  unsigned int qp = _qp;

  return (RankTwoScalarTools::component(_tensor[qp], 0, 0)
          + RankTwoScalarTools::component(_tensor[qp], 1, 1)
          + RankTwoScalarTools::component(_tensor[qp], 2, 2))/3.0;
}
