[Mesh]
  type = GeneratedMesh
  # type =  FileMesh
  dim = 2
  nx = 20
  ny = 17
  nz = 0
  xmax = 1000
  ymax = 866
  zmax = 0
  elem_type = QUAD4
  uniform_refine = 2
[]

[GlobalParams]
  op_num = 4
  grain_num = 4
  var_name_base = etam
  int_width = 30
# PolycrystalVoronoiVoidIC:
  numbub = 5
  bubspac = 110
  radius = 44
# MyPolycrystalVoronoiSpecifiedVoidIC:
  x_positions = '250 750 125   375   625   875   500 1000 125   375   625   875'
  y_positions = '866 866 649.5 649.5 649.5 649.5 433 433  216.5 216.5 216.5 216.5'
  z_positions = '0 0 0 0 0 0 0 0 0 0 0 0'
  radii = '30 30 30 30 30 30 30 30 30 30 30 30'
[]

[Variables]
  # [./PolycrystalVariables]
  # [../]
  [./etam0]
  [../]
  [./etam1]
  [../]
  [./etam2]
  [../]
  [./etam3]
  [../]
  [./etab0]
  [../]
  [./wg]
  [../]
[]

[AuxVariables]
  [./bnds]
    order = FIRST
    family = LAGRANGE
  [../]
[]
[ICs]
  # [./PolycrystalICs] # Use with voids! works well
  #   [./PolycrystalVoronoiVoidIC]
  #     invalue = 1.0
  #     outvalue = 0.0
  #     polycrystal_ic_uo = voronoi
  #   [../]
  # [../]
  # [./PolycrystalICs] # do not use with voids
  #   [./PolycrystalColoringIC]
  #     polycrystal_ic_uo = voronoi
  #   [../]
  # [../]

  [./PolycrystalICs] # Use with voids! works well
  []
      invalue = 1.0
      outvalue = 0.0
      polycrystal_ic_uo = voronoi
    [../]
  [../]

  # # [./PolycrystalICs] # Use with voids! works well
  #   [./action_ic]
  #     invalue = 1.0
  #     outvalue = 0.0
  #     polycrystal_ic_uo = voronoi
  #   [../]
  # # [../]

  # [./bubble_IC]
  #   variable = etab0
  #   type = PolycrystalVoronoiVoidIC
  #   structure_type = voids
  #   invalue = 1.0
  #   outvalue = 0.0
  #   polycrystal_ic_uo = voronoi
  # [../]

  # [./InitialCondition_etab0]
  #   type = SpecifiedSmoothCircleIC
  #   variable = etab0
  #   x_positions = '250 750 125   375   625   875   500 1000 125   375   625   875'
  #   y_positions = '866 866 649.5 649.5 649.5 649.5 433 433  216.5 216.5 216.5 216.5'
  #   z_positions = '0 0 0 0 0 0 0 0 0 0 0 0'
  #   radii = '30 30 30 30 30 30 30 30 30 30 30 30'
  #   int_width = 20 # nm
  #   invalue = 1.0
  #   outvalue = 0
  # [../]


  [./grain00_IC]
    type = PolycrystalVoronoiVoidIC
    structure_type = grains
    variable = etam0
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = voronoi #hex_ic
  [../]
  [./grain01_IC]
    type = PolycrystalVoronoiVoidIC
    structure_type = grains
    variable = etam1
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = voronoi #hex_ic
  [../]
  [./grain02_IC]
    type = PolycrystalVoronoiVoidIC
    structure_type = grains
    variable = etam2
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = voronoi #hex_ic
  [../]
  [./grain03_IC]
    type = PolycrystalVoronoiVoidIC
    structure_type = grains
    variable = etam3
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = voronoi #hex_ic
  [../]
  [./bubble_IC]
    type = PolycrystalVoronoiVoidIC
     # radius =
     # radius_variation = 0
    structure_type = voids
    variable = etab0
    invalue = 1
    outvalue = 0
    polycrystal_ic_uo = voronoi #hex_ic
  [../]
  [./wg_IC]
    type = PolycrystalVoronoiVoidIC
    structure_type = voids
    variable = wg
    invalue = 0.00
    outvalue = 0.00
    polycrystal_ic_uo = voronoi # hex_ic
  [../]

# Kadambi: Check first if this non-action approach works with PolycrystalVoronoiVoidIC? Big NO!

  # [./grain00_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #   structure_type = grains
  #   variable = etam0
  #   invalue = 1
  #   outvalue = 0
  #   polycrystal_ic_uo = voronoi #hex_ic
  # [../]
  # [./grain01_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #   structure_type = grains
  #   variable = etam1
  #   invalue = 1
  #   outvalue = 0
  #   polycrystal_ic_uo = voronoi #hex_ic
  # [../]
  # [./grain02_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #   structure_type = grains
  #   variable = etam2
  #   invalue = 1
  #   outvalue = 0
  #   polycrystal_ic_uo = voronoi #hex_ic
  # [../]
  # [./grain03_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #   structure_type = grains
  #   variable = etam3
  #   invalue = 1
  #   outvalue = 0
  #   polycrystal_ic_uo = voronoi #hex_ic
  # [../]

# MyPolycrystalVoronoiSpecifiedVoidIC bubble_IC and wg_IC works OK with PolycrystalColoringIC Action!
  # [./bubble_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #    # radius =
  #    # radius_variation = 0
  #   structure_type = voids
  #   variable = etab0
  #   invalue = 1
  #   outvalue = 0
  #   polycrystal_ic_uo = voronoi #hex_ic
  # [../]
  # [./wg_IC]
  #   type = MyPolycrystalVoronoiSpecifiedVoidIC
  #   structure_type = voids
  #   variable = wg
  #   invalue = 0.00
  #   outvalue = 0.00
  #   polycrystal_ic_uo = voronoi # hex_ic
  # [../]

  # [./PolycrystalICs] # Use with voids! works well
  #   [./PolycrystalVoronoiVoidIC]
  #     invalue = 1.0
  #     outvalue = 0.0
  #     polycrystal_ic_uo = voronoi
  #   [../]
  # [../]
[]

[UserObjects]
  [./voronoi]
    # type = PolycrystalVoronoi
    type = PolycrystalHex
    # int_width = 0
    grain_num = 4
    x_offset = 0.0
    output_adjacency_matrix = true
  [../]
[]

[BCs]
  [./Periodic]
    [./All] # normal and AEH disp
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
    gamma_names = 'gmb   gmb   gmb   gmb '
  [../]
  [./ACb0_sw]
    type = ACSwitching
    variable = etab0
    mob_name = L
    Fj_names  = 'omegab   omegam'
    hj_names  = 'hb       hm'
    args = 'etam0 etam1 etam2 etam3 wg'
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
# Order parameter eta_m0 for matrix grain 0
  [./ACm0_bulk]
    type = ACGrGrMulti
    variable = etam0
    mob_name = L
    v =           'etab0 etam1 etam2 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm  '
  [../]
  [./ACm0_sw]
    type = ACSwitching
    variable = etam0
    Fj_names  = 'omegab   omegam'
    hj_names  = 'hb       hm'
    args = 'etab0 etam1 etam2 etam3 wg'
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
# Order parameter eta_m1 for matrix grain 1
  [./ACm1_bulk]
    type = ACGrGrMulti
    variable = etam1
    mob_name = L
    v =           'etab0 etam0 etam2 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm  '
  [../]
  [./ACm1_sw]
    type = ACSwitching
    variable = etam1
    mob_name = L
    Fj_names  = 'omegab   omegam'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam2 etam3 wg'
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
# Order parameter eta_m2 for matrix grain 2
  [./ACm2_bulk]
    type = ACGrGrMulti
    variable = etam2
    mob_name = L
    v =           'etab0 etam0 etam1 etam3'
    gamma_names = 'gmb   gmm   gmm   gmm  '
  [../]
  [./ACm2_sw]
    type = ACSwitching
    variable = etam2
    mob_name = L
    Fj_names  = 'omegab   omegam'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam3 wg'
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
# Order parameter eta_m3 for matrix grain 3
  [./ACm3_bulk]
    type = ACGrGrMulti
    variable = etam3
    v =           'etab0 etam0 etam1 etam2'
    gamma_names = 'gmb   gmm   gmm   gmm  '
  [../]
  [./ACm3_sw]
    type = ACSwitching
    variable = etam3
    Fj_names  = 'omegab   omegam'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam2 wg'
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

  [./wg_dot]
    type = SusceptibilityTimeDerivative
    variable = wg
    f_name = chig
    args = '' # in this case chi (the susceptibility) is simply a constant
  [../]
  [./Diffusion_g]
    type = MatDiffusion
    variable = wg
    diffusivity = Dchig
    args = ''
  [../]

  [./coupled_g_etab0dot]
    type = CoupledSwitchingTimeDerivative
    variable = wg
    v = etab0
    Fj_names = 'rhogbub rhogmatrix'
    hj_names = 'hb      hm'
    args = 'etab0 etam0 etam1 etam2 etam3'
  [../]
  [./coupled_g_etam0dot]
    type = CoupledSwitchingTimeDerivative
    variable = wg
    v = etam0
    Fj_names = 'rhogbub rhogmatrix'
    hj_names = 'hb      hm'
    args = 'etab0 etam0 etam1 etam2 etam3'
  [../]
  [./coupled_g_etam1dot]
    type = CoupledSwitchingTimeDerivative
    variable = wg
    v = etam1
    Fj_names = 'rhogbub rhogmatrix'
    hj_names = 'hb      hm'
    args = 'etab0 etam0 etam1 etam2 etam3'
  [../]
  [./coupled_g_etam2dot]
    type = CoupledSwitchingTimeDerivative
    variable = wg
    v = etam2
    Fj_names = 'rhogbub rhogmatrix'
    hj_names = 'hb      hm'
    args = 'etab0 etam0 etam1 etam2 etam3'
  [../]
  [./coupled_g_etam3dot]
    type = CoupledSwitchingTimeDerivative
    variable = wg
    v = etam3
    Fj_names = 'rhogbub rhogmatrix'
    hj_names = 'hb      hm'
    args = 'etab0 etam0 etam1 etam2 etam3'
  [../]
[]

[Materials]
  [./const]
    type = GenericConstantMaterial
    prop_names =  'kappa   L   D     f0b     f0m   mu       gmb 	 gmm  kgbub cgbubeq Va kgmatrix cgmatrixeq  '
    prop_values = '0.5     1   1      0      0   0.004688  1      1.5    1    0.3    1        1       0.1    '
  [../]

  [./hb]
    type = SwitchingFunctionMultiPhaseMaterial
    h_name = hb
    all_etas = 'etab0 etam0 etam1 etam2 etam3'
    phase_etas = 'etab0'
    #outputs = exodus
  [../]
  [./hm]
    type = SwitchingFunctionMultiPhaseMaterial
    h_name = hm
    all_etas = 'etab0 etam0 etam1 etam2 etam3'
    phase_etas = 'etam0 etam1 etam2 etam3'
    #outputs = exodus
  [../]

  [./omegab]
    type = DerivativeParsedMaterial
    args = 'wg'
    f_name = omegab
    material_property_names = 'f0b Va kgbub cgbubeq'
    function = 'f0b - 0.5*wg^2/Va^2/kgbub - wg/Va*cgbubeq '
    derivative_order = 2
    #outputs = exodus
  [../]
# Chemical contribution to grand potential of matrix
  [./omegam]
    type = DerivativeParsedMaterial
    args = 'wg'
    f_name = omegam
    material_property_names = 'f0m Va kgmatrix cgmatrixeq'
    function = 'f0m- 0.5*wg^2/Va^2/kgmatrix - wg/Va*cgmatrixeq '
    derivative_order = 2
    #outputs = exodus
  [../]

  [./rhogbub]
    type = DerivativeParsedMaterial
    args = 'wg'
    f_name = rhogbub
    material_property_names = 'Va kgbub cgbubeq'
    function = 'wg/Va^2/kgbub + cgbubeq/Va'
    derivative_order = 2
    #outputs = exodus
  [../]
  [./rhogmatrix]
    type = DerivativeParsedMaterial
    args = 'wg'
    f_name = rhogmatrix
    material_property_names = 'Va kgmatrix cgmatrixeq'
    function = 'wg/Va^2/kgmatrix + cgmatrixeq/Va'
    derivative_order = 2
    #outputs = exodus
  [../]

  [./Mobility_g]
    type = DerivativeParsedMaterial
    f_name = Dchig
    material_property_names = 'D chig'
    function = 'D*chig'
    derivative_order = 2
    #outputs = exodus
  [../]
  [./chig]
    type = DerivativeParsedMaterial
    f_name = chig
    args = 'wg'
    material_property_names = 'Va hb kgbub hm kgmatrix '
    function = '(hm/kgmatrix + hb/kgbub) / Va^2'
    derivative_order = 2
    outputs = exodus
  [../]
[]

[AuxKernels]
  [./BndsCalc]
    type = BndsCalcAux
    variable = bnds
    execute_on = 'timestep_end'
  [../]
[]

[Preconditioning]
  [./SMP]
    type = SMP
    full = true
  [../]
[]

# [Executioner]
#   type = Transient
#   scheme = bdf2
#   solve_type = PJFNK
#   petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart -pc_hypre_boomeramg_strong_threshold'
#   petsc_options_value = 'hypre boomeramg 31 0.7'
#   l_tol = 1.0e-4
#   l_max_its = 30
#   nl_max_its = 40
#   nl_rel_tol = 1.0e-7
#   start_time = 0.0
#   num_steps = 50
#   [./TimeStepper]
#     type = IterationAdaptiveDT
#     dt = 0.01
#     growth_factor = 1.2
#     cutback_factor = 0.8
#     optimal_iterations = 8
#   [../]
#   [./Adaptivity]
#     initial_adaptivity = 2
#     refine_fraction = 0.8
#     coarsen_fraction = 0.05
#     max_h_level = 3
#   [../]
# []

[Executioner]
  # Preconditioned JFNK (default)
  type = Transient
  nl_max_its = 15
  scheme = bdf2
  #solve_type = NEWTON
  solve_type = PJFNK
  petsc_options_iname = '-pc_type -pc_asm_overlap -sub_pc_type'
  petsc_options_value = 'asm      1               lu'
  l_max_its = 45
  l_tol = 1.0e-4
  nl_rel_tol = 1.0e-8
  start_time = 0.0
  num_steps = 100
  # end_time = 1.0e9
  nl_abs_tol = 1e-9
  [./TimeStepper]
    type = IterationAdaptiveDT
    dt = 0.5
    optimal_iterations = 8
    iteration_window = 2
  [../]
[]

[Outputs]
  execute_on = 'timestep_end'
  exodus = true
  csv = true
  checkpoint = true
[]
