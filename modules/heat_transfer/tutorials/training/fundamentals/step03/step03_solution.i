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

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [source]
    type = BodyForce
    variable = T
    value = 800000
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
  [q_left]
    type = SideDiffusiveFluxAverage
    variable = T
    boundary = left
    diffusivity = thermal_conductivity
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
