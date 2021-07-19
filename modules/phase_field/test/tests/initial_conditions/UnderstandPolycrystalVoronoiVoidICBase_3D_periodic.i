[Mesh]
  type = GeneratedMesh
  dim = 3
  nx = 50
  ny = 50
  nz = 10
  xmax = 125
  ymax = 125
  zmax = 25
  elem_type = HEX8
  uniform_refine = 1
[]

[GlobalParams]
  op_num = 8
  grain_num = 8
  # total_bub = 16
  var_name_base = gr
  int_width = 10
  invalue = 1
  outvalue = 0.1
  radius = 10
  contact_angle = 70
  numbub = 5
  bubspac = 30
  # num_tries = 100
[]

[Variables]
  [./c]
  [../]
  [./w]
    scaling = 1.0e4
  [../]
  [./PolycrystalVariables]
  [../]
[]

[AuxVariables]
  [./bnds]
    order = FIRST
    family = LAGRANGE
  [../]
[]

[ICs]
  [./PolycrystalICs]
    [./PolycrystalVoronoiVoidIC]
      polycrystal_ic_uo = voronoi
      3D_spheres = true
      radius_variation = 0
      radius_variation_type = none
    [../]
  [../]
  [./c_IC]
    variable = c
    type = PolycrystalVoronoiVoidIC
    structure_type = voids
    polycrystal_ic_uo = voronoi
    3D_spheres = true
    radius_variation = 0
    radius_variation_type = none
    # numtries = 10000
  [../]
[]

[UserObjects]
  [./voronoi]
    type = PolycrystalVoronoi
    rand_seed = 15997 # 10
    columnar_3D = false
    # int_width = 0
  [../]
[]

[BCs]
  [./Periodic]
    [./all]
      auto_direction = 'x y'
    [../]
  [../]
[]

[Problem]
  type = FEProblem
  solve = false
[]

[AuxKernels]
  [./BndsCalc]
    type = BndsCalcAux
    variable = bnds
    v = 'gr0 gr1 gr2 gr3 gr4 gr5 gr6 gr7 c'
    execute_on = 'timestep_end'
  [../]
[]

[Executioner]
  type = Transient
  num_steps = 1
[]

[Outputs]
  exodus = true
[]
