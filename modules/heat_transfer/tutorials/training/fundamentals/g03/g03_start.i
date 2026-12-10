[Mesh]
  [bar]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 20
    ny = 4
    xmax = 0.1
    ymax = 0.02
  []
[]

[Variables]
  [T]
  []
[]

[Functions]
  [mms_source_fn]
    type = ParsedFunction
    expression = '888264.3961 * sin(47.123890 * x)'
  []
  [exact_fn]
    type = ParsedFunction
    expression = '300 + 50*x/0.1 + 40*sin(1.5*pi*x/0.1)'
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [mms_source]
    type = BodyForce
    variable = T
    function = mms_source_fn
  []
[]

[Materials]
  [thermal]
    type = HeatConductionMaterial
    thermal_conductivity = 10
  []
[]

[BCs]
  [left]
    type = DirichletBC
    variable = T
    boundary = left
    value = 300
  []
  [right]
    type = DirichletBC
    variable = T
    boundary = right
    value = 310
  []
[]

[Postprocessors]
  [T_x000]
    type = PointValue
    variable = T
    point = '0.000 0.010 0'
  []
  [T_x025]
    type = PointValue
    variable = T
    point = '0.025 0.010 0'
  []
  [T_x050]
    type = PointValue
    variable = T
    point = '0.050 0.010 0'
  []
  [T_x075]
    type = PointValue
    variable = T
    point = '0.075 0.010 0'
  []
  [T_x100]
    type = PointValue
    variable = T
    point = '0.100 0.010 0'
  []
  [l2_error]
    type = ElementL2Error
    variable = T
    function = exact_fn
  []
[]

[Executioner]
  type = Steady
[]

[Outputs]
  exodus = true

  [csv]
    type = CSV
    execute_on = final
    append_object_name = false
  []
[]
