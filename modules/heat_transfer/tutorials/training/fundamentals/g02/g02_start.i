[Mesh]
  [bar]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 10
    ny = 4
    xmax = 0.1
    ymax = 0.02
  []
[]

[Variables]
  [T]
    order = FIRST
  []
[]

[Functions]
  [exact_fn]
    type = ParsedFunction
    expression = '300 + 100*sin(pi*x/0.1)'
  []
  [source_fn]
    type = ParsedFunction
    expression = '986960.4401 * sin(pi*x/0.1)'
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [source]
    type = BodyForce
    variable = T
    function = source_fn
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
    value = 300
  []
[]

[Postprocessors]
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
  [l2_error]
    type = ElementL2FunctorError
    approximate = T
    exact = exact_fn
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
