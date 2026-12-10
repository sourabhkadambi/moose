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
    initial_condition = 500
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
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
    value = 500
  []
  [right_convection]
    type = ConvectiveHeatFluxBC
    variable = T
    boundary = right
    T_infinity = 300
    heat_transfer_coefficient = 50
  []
  [right_radiation]
    type = FunctionRadiativeBC
    variable = T
    boundary = right
    emissivity_function = 0.8
    Tinfinity = 300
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
