[Mesh]
  [base]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 40
    ny = 4
    xmax = 0.1
    ymax = 0.02
  []
  [insulation_block]
    type = SubdomainBoundingBoxGenerator
    input = base
    bottom_left = '0 0 0'
    top_right = '0.02 0.02 0'
    block_id = 1
    block_name = insulation
  []
  [concrete_block]
    type = SubdomainBoundingBoxGenerator
    input = insulation_block
    bottom_left = '0.02 0 0'
    top_right = '0.08 0.02 0'
    block_id = 2
    block_name = concrete
  []
  [steel_block]
    type = SubdomainBoundingBoxGenerator
    input = concrete_block
    bottom_left = '0.08 0 0'
    top_right = '0.1 0.02 0'
    block_id = 3
    block_name = steel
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
[]

[Materials]
  [k_insulation]
    type = HeatConductionMaterial
    thermal_conductivity = 0.05
    block = insulation
  []
  [k_concrete]
    type = HeatConductionMaterial
    thermal_conductivity = 1.0
    block = concrete
  []
  [k_steel]
    type = HeatConductionMaterial
    thermal_conductivity = 50.0
    block = steel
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
    value = 280
  []
[]

[Postprocessors]
  [T_x000]
    type = PointValue
    variable = T
    point = '0.000 0.010 0'
  []
  [T_x020]
    type = PointValue
    variable = T
    point = '0.020 0.010 0'
  []
  [T_x080]
    type = PointValue
    variable = T
    point = '0.080 0.010 0'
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
