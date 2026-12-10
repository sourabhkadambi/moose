[Mesh]
  coord_type = RZ
  [regions]
    type = CartesianMeshGenerator
    dim = 2
    dx = '0.0041 0.0001 0.0006'
    ix = '205 5 30'
    dy = '0.001'
    iy = '2'
    subdomain_id = '1 2 3'
  []
  [names]
    type = RenameBlockGenerator
    input = regions
    old_block = '1 2 3'
    new_block = 'fuel gap clad'
  []
  [fuel_surface]
    type = SideSetsBetweenSubdomainsGenerator
    input = names
    primary_block = fuel
    paired_block = gap
    new_boundary = fuel_surface
  []
  [clad_inner]
    type = SideSetsBetweenSubdomainsGenerator
    input = fuel_surface
    primary_block = clad
    paired_block = gap
    new_boundary = clad_inner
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
    type = SideAverageValue
    variable = T
    boundary = fuel_surface
  []
  [T_clad_inner]
    type = SideAverageValue
    variable = T
    boundary = clad_inner
  []
  [T_clad_outer]
    type = SideAverageValue
    variable = T
    boundary = right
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
