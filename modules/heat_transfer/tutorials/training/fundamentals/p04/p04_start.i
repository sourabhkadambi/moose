[Problem]
  coord_type = RZ
[]

[Mesh]
  [base]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 240
    ny = 2
    xmax = 0.0048
    ymax = 0.001
  []
  [fuel_block]
    type = SubdomainBoundingBoxGenerator
    input = base
    bottom_left = '0 0 0'
    top_right = '0.0041 0.001 0'
    block_id = 1
    block_name = fuel
  []
  [gap_block]
    type = SubdomainBoundingBoxGenerator
    input = fuel_block
    bottom_left = '0.0041 0 0'
    top_right = '0.0042 0.001 0'
    block_id = 2
    block_name = gap
  []
  [clad_block]
    type = SubdomainBoundingBoxGenerator
    input = gap_block
    bottom_left = '0.0042 0 0'
    top_right = '0.0048 0.001 0'
    block_id = 3
    block_name = clad
  []
[]

[Variables]
  [T]
    initial_condition = 600
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [fission_heat]
    type = BodyForce
    variable = T
    value = 3.0e8
    block = fuel
  []
[]

[Materials]
  [k_fuel]
    type = HeatConductionMaterial
    thermal_conductivity = 3.0
    block = fuel
  []
  [k_gap]
    type = HeatConductionMaterial
    thermal_conductivity = 0.15
    block = gap
  []
  [k_clad]
    type = HeatConductionMaterial
    thermal_conductivity = 16.0
    block = clad
  []
[]

[BCs]
  [clad_outer]
    type = DirichletBC
    variable = T
    boundary = right
    value = 600
  []
[]

[Postprocessors]
  [T_centerline]
    type = PointValue
    variable = T
    point = '0.0 0.0005 0'
  []
  [T_fuel_surface]
    type = PointValue
    variable = T
    point = '0.00409 0.0005 0'
  []
  [T_gap_outer_edge]
    type = PointValue
    variable = T
    point = '0.00419 0.0005 0'
  []
  [T_clad_outer]
    type = PointValue
    variable = T
    point = '0.0048 0.0005 0'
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
