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
    initial_condition = 300
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [time]
    type = HeatConductionTimeDerivative
    variable = T
    specific_heat = specific_heat
    density_name = density
  []
[]

[Materials]
  [thermal]
    type = HeatConductionMaterial
    thermal_conductivity = 10
    specific_heat = 500
  []
  [density]
    type = GenericConstantMaterial
    prop_names = density
    prop_values = 8000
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
    value = 400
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
  type = Transient
  dt = 100
  end_time = 2000
  nl_abs_tol = 1e-8
[]

[Outputs]
  exodus = true

  [csv]
    type = CSV
    execute_on = final
    append_object_name = false
  []
[]
