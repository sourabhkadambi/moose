[Mesh]
  [bar]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 10
    ny = 2
    xmax = 0.1
    ymax = 0.01
  []
[]

[Variables]
  [T]
    initial_condition = 0
  []
[]

[Functions]
  [hot_end_fn]
    type = ParsedFunction
    expression = '100*sin(pi*t/40)'
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [time_derivative]
    type = HeatConductionTimeDerivative
    variable = T
    specific_heat = specific_heat
    density_name = density
  []
[]

[Materials]
  [thermal]
    type = HeatConductionMaterial
    thermal_conductivity = 35.0
    specific_heat = 440.5
  []
  [density]
    type = GenericConstantMaterial
    prop_names = density
    prop_values = 7200
  []
[]

[BCs]
  [cold_end]
    type = DirichletBC
    variable = T
    boundary = left
    value = 0
  []
  [hot_end]
    type = FunctionDirichletBC
    variable = T
    boundary = right
    function = hot_end_fn
  []
[]

[Postprocessors]
  [T_x008]
    type = PointValue
    variable = T
    point = '0.08 0.005 0'
  []
[]

[Executioner]
  type = Transient
  dt = 1.0
  end_time = 32.0
[]

[Outputs]
  exodus = true

  [csv]
    type = CSV
    execute_on = final
    append_object_name = false
  []
[]
