[Mesh]
  type = GeneratedMesh
  dim = 2
  nx = 20
  ny = 20
  nz = 0
  xmax = 1000
  ymax = 1000
  zmax = 0
  elem_type = QUAD4
  uniform_refine = 2
[]

[GlobalParams]
  op_num = 4
  grain_num = 4 # 36 possible? # SBK
  var_name_base = etam
  int_width = 30
# PolycrystalVoronoiVoidIC:
  numbub = 5
  bubspac = 80
  radius = 40
# MyPolycrystalVoronoiSpecifiedVoidIC:
  # x_positions = '250 750 125   375   625   875   500 1000 125   375   625   875'
  # y_positions = '866 866 649.5 649.5 649.5 649.5 433 433  216.5 216.5 216.5 216.5'
  # z_positions = '0 0 0 0 0 0 0 0 0 0 0 0'
  # radii = '30 30 30 30 30 30 30 30 30 30 30 30'
[]

[Variables]
  [./PolycrystalVariables]
  [../]
  [./etab0]
  [../]
  [./dx_xx] # chix_xx corrector for AEH
  [../]
  [./dx_yy]
  [../]
  [./dx_xy]
  [../]
  [./dy_xx]
  [../]
  [./dy_yy]
  [../]
  [./dy_xy]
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
    # [./MyPolycrystalVoronoiSpecifiedVoidIC]
      invalue = 1.0
      outvalue = 0.0
      # rand_seed = 15555
      # radius_variation = 4
      # radius_variation_type = normal
      polycrystal_ic_uo = hex_ic_uo
    [../]
  [../]
  [./bubble_IC]
    type = PolycrystalVoronoiVoidIC
    # type = MyPolycrystalVoronoiSpecifiedVoidIC
    structure_type = voids
    variable = etab0
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = hex_ic_uo
  [../]
[]

[UserObjects]
  [./hex_ic_uo]
    type = PolycrystalVoronoi
    coloring_algorithm = jp
    rand_seed = 12444
    output_adjacency_matrix = true
  [../]
[]

[BCs]
  [./Periodic]
    [./All]
      auto_direction = 'x y'
    [../]
  [../]
[]

[Kernels]
  [./ACb0_bulk]
    type = ACGrGrMulti
    variable = etab0
    mob_name = L
    v =           'etam0 etam1 etam2 etam3'
    gamma_names = 'gmb   gmb   gmb   gmb'
  [../]
  [./ACb0_sw]
    type = ACSwitching
    variable = etab0
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etam0 etam1 etam2 etam3'
  [../]
  [./ACb0_int]
    type = ACInterface
    variable = etab0
    mob_name = L
    kappa_name = kappa
  [../]
  [./eb0_dot]
    type = TimeDerivative
    variable = etab0
  [../]

  [./ACm0_bulk]
    type = ACGrGrMulti
    variable = etam0
    mob_name = L
    v =           'etab0 etam1 etam2 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm'
  [../]
  [./ACm0_sw]
    type = ACSwitching
    variable = etam0
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam1 etam2 etam3'
  [../]
  [./ACm0_int]
    type = ACInterface
    variable = etam0
    mob_name = L
    kappa_name = kappa
  [../]
  [./em0_dot]
    type = TimeDerivative
    variable = etam0
  [../]

  [./ACm1_bulk]
    type = ACGrGrMulti
    variable = etam1
    mob_name = L
    v =           'etab0 etam0 etam2 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm'
  [../]
  [./ACm1_sw]
    type = ACSwitching
    variable = etam1
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam2 etam3'
  [../]
  [./ACm1_int]
    type = ACInterface
    variable = etam1
    mob_name = L
    kappa_name = kappa
  [../]
  [./em1_dot]
    type = TimeDerivative
    variable = etam1
  [../]

  [./ACm2_bulk]
    type = ACGrGrMulti
    variable = etam2
    mob_name = L
    v =           'etab0 etam0 etam1 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm'
  [../]
  [./ACm2_sw]
    type = ACSwitching
    variable = etam2
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam3'
  [../]
  [./ACm2_int]
    type = ACInterface
    variable = etam2
    mob_name = L
    kappa_name = kappa
  [../]
  [./em2_dot]
    type = TimeDerivative
    variable = etam2
  [../]

  [./ACm3_bulk]
    type = ACGrGrMulti
    variable = etam3
    v =           'etab0 etam0 etam1 etam2'
    gamma_names = 'gmb   gmm   gmm   gmm'
  [../]
  [./ACm3_sw]
    type = ACSwitching
    variable = etam3
    Fj_names  = 'f0b     f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam2'
  [../]
  [./ACm3_int]
    type = ACInterface
    variable = etam3
    kappa_name = kappa
  [../]
  [./em3_dot]
    type = TimeDerivative
    variable = etam3
  [../]
[]

[Materials]
  [./const]
    type = GenericConstantMaterial
    prop_names =  'kappa      L     D   f0b  f0m    mu       gmb 	      gmm  '
    prop_values = '0.2109     1     1    0    0   0.0019    0.7857      1.5  '
  [../]
[]

[Preconditioning]
  [./SMP]
    type = SMP
    full = true
  [../]
[]

[Executioner]
  type = Transient
  scheme = bdf2
  solve_type = PJFNK
  petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart -pc_hypre_boomeramg_strong_threshold'
  petsc_options_value = 'hypre boomeramg 31 0.7'
  l_tol = 1.0e-4
  l_max_its = 30
  nl_max_its = 40
  nl_rel_tol = 1.0e-7
  start_time = 0.0

  num_steps = 3

  [./TimeStepper]
    type = IterationAdaptiveDT
    dt = 0.01
    growth_factor = 1.2
    cutback_factor = 0.8
    optimal_iterations = 8
  [../]
  # [./Adaptivity]
  #   initial_adaptivity = 2
  #   refine_fraction = 0.8
  #   coarsen_fraction = 0.05
  #   max_h_level = 3
  # [../]
[]

[Outputs]
  execute_on = 'timestep_end'
  exodus = true
  csv = true
  checkpoint = true
[]
