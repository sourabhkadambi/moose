[Mesh]
  type = GeneratedMesh
  # type =  FileMesh
  dim = 2
  nx = 20
  ny = 20 #17
  nz = 0
  xmax = 5317 # 1808
  ymax = 5317 # 1808 # 866
  zmax = 0
  elem_type = QUAD4
  uniform_refine = 2
[]

[GlobalParams]
  op_num = 10
  grain_num = 36
  var_name_base = etam
  int_width = 90 #30
  # rand_seed = 12444
# PolycrystalVoronoiVoidIC:
  numbub = 96 # 45 # 50 # 5
  bubspac = 350 # 190 # 110
  radius = 200 # 50 # Shenyang: 100 nm
  radius_variation = 0 # 8
  radius_variation_type = normal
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
  # [./elastic_strain11]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./elastic_strain22]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./elastic_strain12]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./unique_grains]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./var_indices]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  [./C1111]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./C1122]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./C1212]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./C2211]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./C2222]
    order = CONSTANT
    family = MONOMIAL
  [../]
[]

[ICs]
  [./PolycrystalICs]
    [./PolycrystalVoronoiVoidIC]
    # [./MyPolycrystalVoronoiSpecifiedVoidIC]
      # rand_seed = 12444
      invalue = 1.0
      outvalue = 0.0
      # rand_seed = 12444
      # radius_variation = 4
      # radius_variation_type = normal
      polycrystal_ic_uo = voronoi_ic_uo
    [../]
  [../]

  [./bubble_IC]
    type = PolycrystalVoronoiVoidIC
    # type = MyPolycrystalVoronoiSpecifiedVoidIC
    # rand_seed = 12444
    structure_type = voids
    variable = etab0
    invalue = 1
    outvalue = 0
     # radius_variation = 5
     # radius_variation_type = normal
    polycrystal_ic_uo = voronoi_ic_uo
  [../]
[]

[UserObjects]
  [./voronoi_ic_uo]
    type = PolycrystalVoronoi
    coloring_algorithm = bt
    rand_seed = 12444
    # type = PolycrystalHex
    # int_width = 0
    # grain_num = 4
    # grain_num = 0
    # x_offset = 0.0
    # rand_seed = 12444
    output_adjacency_matrix = true
  [../]
  # [./hex_ic_uo] # random voronoi
  #   # type = PolycrystalVoronoi
  #   type = PolycrystalHex
  #   # int_width = 0
  #   grain_num = 4
  #   x_offset = 0.0
  #   output_adjacency_matrix = true
  # [../]
  [./euler_angle_file]
    type = EulerAngleFileReader
    file_name =  grn_36_rand_2D.tex
  [../]
  [./grain_tracker]
    type = GrainTrackerElasticity
    # connecting_threshold = 0.09
    threshold = 0.2
    compute_var_to_feature_map = true
    execute_on = 'initial timestep_begin timestep_end' # timestep_end ?
    flood_entity_type = ELEMENTAL
    fill_method = symmetric9
    # C_ijkl = '299e0 59e0 30e0 231e0 144e0 364e0 100e0 150e0 132e0' # Yipeng a-U
    # C_ijkl = '101.5e0 48.7e0 48.7e0 101.5e0 48.7e0 101.5e0 26.4e0 26.4e0 26.4e0' # UMo FY20 USHPRR polycrystal_ic_uo
    C_ijkl = '140.2239e3 89.5744e3 89.5744e3 140.2239e3 89.5744e3 140.2239e3 38.7262e3 38.7262e3 38.7262e3'
            # C1111  C1122  C1133  C2222  C2233  C3333  C2323   C1313  C1212
              #  c11    c12    c13    c22    c23    c33    c44     c55    c66
    euler_angle_provider = euler_angle_file
    outputs = csv
  [../]
[]

[BCs]
  [./Periodic]
    [./All] #  AEH disp
      auto_direction = 'x y'
    [../]
  [../]
  [./dy_xx_top_bottom]
    type = DirichletBC
    variable = dy_xx
    boundary = 'top bottom'
    value = 0
  [../]
  [./dy_yy_top_bottom]
    type = DirichletBC
    variable = dy_yy
    boundary = 'top bottom'
    value = 0
  [../]
  [./dy_xy_top_bottom]
    type = DirichletBC
    variable = dy_xy
    boundary = 'top bottom'
    value = 0
  [../]
  [./dx_xx_left_right]
    type = DirichletBC
    variable = dx_xx
    boundary = 'left right'
    value = 0.0
  [../]
  [./dx_yy_left_right]
    type = DirichletBC
    variable = dx_yy
    boundary = 'left right'
    value = 0.0
  [../]
  [./dx_xy_left_right]
    type = DirichletBC
    variable = dx_xy
    boundary = 'left right'
    value = 0.0
  [../]
[]

[Kernels]
  [./ACb0_bulk]
    type = ACGrGrMulti
    variable = etab0
    mob_name = L
    v =           'etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    gamma_names = 'gmb   gmb   gmb   gmb    gmb  gmb   gmb   gmb   gmb    gmb'
    # mu = mu # taken by ACGrGrBase
  [../]
  [./ACb0_sw]
    type = ACSwitching
    variable = etab0
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9' # wg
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
    v =           'etab0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    gamma_names = 'gmb   gmm   gmm   gmm  gmm     gmb   gmb   gmb   gmb    gmb'
    # mu = mu # taken by ACGrGrBase
  [../]
  [./ACm0_sw]
    type = ACSwitching
    variable = etam0
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9' # wg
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
    v =           'etab0 etam0 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    gamma_names = 'gmb   gmm   gmm   gmm  gmm   gmb   gmb   gmb   gmb    gmb'
  [../]
  [./ACm1_sw]
    type = ACSwitching
    variable = etam1
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9' # wg
    # mu = mu # taken by ACGrGrBase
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
    v =           'etab0 etam0 etam1 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    gamma_names = 'gmb   gmm   gmm   gmm  gmm   gmb   gmb   gmb   gmb    gmb'
    # mu = mu # taken by ACGrGrBase
  [../]
  [./ACm2_sw]
    type = ACSwitching
    variable = etam2
    mob_name = L
    Fj_names  = 'f0b      f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam3 etam4 etam5 etam6 etam7 etam8 etam9' # wg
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
    v =           'etab0 etam0 etam1 etam2 etam4 etam5 etam6 etam7 etam8 etam9'
    gamma_names = 'gmb   gmm   gmm   gmm  gmm   gmb   gmb   gmb   gmb    gmb'
    # mu = mu # taken by ACGrGrBase
  [../]
  [./ACm3_sw]
    type = ACSwitching
    variable = etam3
    Fj_names  = 'f0b     f0m'
    hj_names  = 'hb       hm'
    args = 'etab0 etam0 etam1 etam2 etam4 etam5 etam6 etam7 etam8 etam9' # wg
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
  # Order parameter eta_m4 for matrix grain 3
    [./ACm4_bulk]
      type = ACGrGrMulti
      variable = etam4
      v =           'etab0 etam0 etam1 etam2 etam3 etam5 etam6 etam7 etam8 etam9'
      gamma_names = 'gmb   gmm   gmm   gmm  gmm   gmb   gmb   gmb   gmb    gmb'
      # mu = mu # taken by ACGrGrBase
    [../]
    [./ACm4_sw]
      type = ACSwitching
      variable = etam4
      Fj_names  = 'f0b     f0m'
      hj_names  = 'hb       hm'
      args = 'etab0 etam0 etam1 etam2 etam3 etam5 etam6 etam7 etam8 etam9' # wg
    [../]
    [./ACm4_int]
      type = ACInterface
      variable = etam4
      kappa_name = kappa
    [../]
    [./em4_dot]
      type = TimeDerivative
      variable = etam4
    [../]

    # Order parameter eta_m5 for matrix grain 2
      [./ACm5_bulk]
        type = ACGrGrMulti
        variable = etam5
        mob_name = L
        v =           'etab0 etam0 etam1 etam2  etam3 etam4 etam6 etam7 etam8 etam9'
        gamma_names = 'gmb   gmm   gmm   gmm   gmm  gmm    gmb   gmb   gmb    gmb'
        # mu = mu # taken by ACGrGrBase
      [../]
      [./ACm5_sw]
        type = ACSwitching
        variable = etam5
        mob_name = L
        Fj_names  = 'f0b      f0m'
        hj_names  = 'hb       hm'
        args = 'etab0 etam0 etam1 etam2  etam3 etam4 etam6 etam7 etam8 etam9' # wg
      [../]
      [./ACm5_int]
        type = ACInterface
        variable = etam5
        mob_name = L
        kappa_name = kappa
      [../]
      [./em5_dot]
        type = TimeDerivative
        variable = etam5
      [../]
    # Order parameter eta_m3 for matrix grain 3
      [./ACm6_bulk]
        type = ACGrGrMulti
        variable = etam6
        v =           'etab0 etam0 etam1 etam2 etam3  etam4 etam5 etam7 etam8 etam9'
        gamma_names = 'gmb   gmm   gmm   gmm   gmm  gmm   gmb   gmb   gmb    gmb'
        # mu = mu # taken by ACGrGrBase
      [../]
      [./ACm6_sw]
        type = ACSwitching
        variable = etam6
        Fj_names  = 'f0b     f0m'
        hj_names  = 'hb       hm'
        args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam7 etam8 etam9' # wg
      [../]
      [./ACm6_int]
        type = ACInterface
        variable = etam6
        kappa_name = kappa
      [../]
      [./em6_dot]
        type = TimeDerivative
        variable = etam6
      [../]

      # Order parameter eta_m2 for matrix grain 2
        [./ACm7_bulk]
          type = ACGrGrMulti
          variable = etam7
          mob_name = L
          v =           'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam8 etam9'
          gamma_names = 'gmb   gmm   gmm    gmm    gmm  gmm   gmb   gmb   gmb    gmb'
          # mu = mu # taken by ACGrGrBase
        [../]
        [./ACm7_sw]
          type = ACSwitching
          variable = etam7
          mob_name = L
          Fj_names  = 'f0b      f0m'
          hj_names  = 'hb       hm'
          args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam8 etam9' # wg
        [../]
        [./ACm7_int]
          type = ACInterface
          variable = etam7
          mob_name = L
          kappa_name = kappa
        [../]
        [./em7_dot]
          type = TimeDerivative
          variable = etam7
        [../]
      # Order parameter eta_m3 for matrix grain 3
        [./ACm8_bulk]
          type = ACGrGrMulti
          variable = etam8
          v =           'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7  etam9'
          gamma_names = 'gmb   gmm   gmm   gmm    gmm     gmm   gmb   gmb   gmb     gmb'
          # mu = mu # taken by ACGrGrBase
        [../]
        [./ACm8_sw]
          type = ACSwitching
          variable = etam8
          Fj_names  = 'f0b     f0m'
          hj_names  = 'hb       hm'
          args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam9' # wg
        [../]
        [./ACm8_int]
          type = ACInterface
          variable = etam8
          kappa_name = kappa
        [../]
        [./em8_dot]
          type = TimeDerivative
          variable = etam8
        [../]
        # Order parameter eta_m2 for matrix grain 2
          [./ACm9_bulk]
            type = ACGrGrMulti
            variable = etam9
            mob_name = L
            v =           'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 '
            gamma_names = 'gmb   gmm   gmm   gmm   gmm  gmm   gmb   gmb   gmb   gmb '
            # mu = mu # taken by ACGrGrBase
          [../]
          [./ACm9_sw]
            type = ACSwitching
            variable = etam9
            mob_name = L
            Fj_names  = 'f0b      f0m'
            hj_names  = 'hb       hm'
            args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8' # wg
          [../]
          [./ACm9_int]
            type = ACInterface
            variable = etam9
            mob_name = L
            kappa_name = kappa
          [../]
          [./em9_dot]
            type = TimeDerivative
            variable = etam9
          [../]

  [./div_x_xx]
    type = StressDivergenceTensors
    component = 0
    variable = dx_xx
    displacements = 'dx_xx dy_xx'
    use_displaced_mesh = false
    base_name = xx
  [../]
  [./div_y_xx]
    type = StressDivergenceTensors
    component = 1
    variable = dy_xx
    displacements = 'dx_xx dy_xx'
    use_displaced_mesh = false
    base_name = xx
  [../]
  [./div_x_yy]
    type = StressDivergenceTensors
    component = 0
    variable = dx_yy
    displacements = 'dx_yy dy_yy'
    use_displaced_mesh = false
    base_name = yy
  [../]
  [./div_y_yy]
    type = StressDivergenceTensors
    component = 1
    variable = dy_yy
    displacements = 'dx_yy dy_yy'
    use_displaced_mesh = false
    base_name = yy
  [../]
  [./div_x_xy]
    type = StressDivergenceTensors
    component = 0
    variable = dx_xy
    displacements = 'dx_xy dy_xy'
    use_displaced_mesh = false
    base_name = xy
  [../]
  [./div_y_xy]
    type = StressDivergenceTensors
    component = 1
    variable = dy_xy
    displacements = 'dx_xy dy_xy'
    use_displaced_mesh = false
    base_name = xy
  [../]

  [./aeh_dx_xx]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dx_xx
    component = 0
    column = xx
    base_name = xx
  [../]
  [./aeh_dy_xx]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dy_xx
    component = 1
    column = xx
    base_name = xx
  [../]
  [./aeh_dx_yy]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dx_yy
    component = 0
    column = yy
    base_name = yy
  [../]
  [./aeh_dy_yy]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dy_yy
    component = 1
    column = yy
    base_name = yy
  [../]
  [./aeh_dx_xy]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dx_xy
    component = 0
    column = xy
    base_name = xy
  [../]
  [./aeh_dy_xy]
    type = AsymptoticExpansionHomogenizationKernel
    variable = dy_xy
    component = 1
    column = xy
    base_name = xy
  [../]
[]

[Materials]
  # [./const]
  #   type = GenericConstantMaterial
  #   prop_names =  'kappa      L     D     f0b     f0m   mu       gmb 	      gmm  '
  #   prop_values = '0.2109     1    0.1      0      0   0.0019   0.7857      1.5  '  # Larry: L = 0.1, D = 0.01
  # [../]
  [./const1_new_U10Mo] # GB = 0.5, SF = 1.5 J/m2, angle = 160
    type = GenericConstantMaterial
    prop_names =  'kappa      L     D     f0b     f0m    mu       gmb 	      gmm   T'
    prop_values = '0.1758     1     1      0      0    0.0016    1.4142      1.5    800'
  [../]

  [./hb]
    type = SwitchingFunctionMultiPhaseMaterial
    h_name = hb
    all_etas = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    phase_etas = 'etab0'
    #outputs = exodus
  [../]
  [./hm]
    type = SwitchingFunctionMultiPhaseMaterial
    h_name = hm
    all_etas = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    phase_etas = 'etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    #outputs = exodus
  [../]

  [./PolyGrElasticityTensor]
    type = ComputePolycrystalElasticityTensor # computes _elasticity_tensor
    block = 0
    base_name = Cijkl_polyGr # if base_name given, use with CompositeElasticityTensor
    grain_tracker = grain_tracker
    # v = 'c'
    # base_name = disp
    # output_properties = 'Cijkl_polyGr'
  [../]
  [./elasticity_tensor_bubble]
    type = ComputeElasticityTensor
    block = 0
    base_name = Cijkl_bub
    # C_ijkl = '1e-3 1e-3 1e-3 1e-3 1e-3 1e-3 1e-3 1e-3 1e-3'
    # C_ijkl = '45e0 15e0 15e0 15e0 15e0 45e0 15e0 15e0 15e0' # See Shenyang for U-Mo
    # C_ijkl = '0.01*90e3 0.01*30e3 0.01*30e3 0.01*90e3 0.01*30e3 0.01*90e3 0.01*30e3 0.01*30e3 0.01*30e3'
    # C_ijkl = '9.0e3 3.0e3  3.0e3  9.0e3  3.0e3  9.0e3  3.0e3  3.0e3 3.0e3' # See Shenyang: E0 = 0.1
    C_ijkl = '27.0e3 9.0e3  9.0e3  27.0e3  9.0e3  27.0e3  9.0e3  9.0e3 9.0e3' # See Shenyang for Xe GB in U-Mo
    fill_method = symmetric9
    # output_properties = 'Cijkl_bub'
    # base_name =
  [../]
  [./elasticity_tensor_polyGr_bub_composite]
    type = CompositeElasticityTensor
    block = 0
    tensors = 'Cijkl_polyGr Cijkl_bub'
    weights = 'hm            hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9' # wg
    # base_name = Cijkl_composite
  [../]

  [./elastic_stress_xx]
    type = ComputeLinearElasticStress
    base_name = xx
  [../]
  [./elastic_stress_yy]
    type = ComputeLinearElasticStress
    base_name = yy
  [../]
  [./elastic_stress_xy]
    type = ComputeLinearElasticStress
    base_name = xy
  [../]

  # [./eigenstrain_matrix]
  #   type = GenericConstantRankTwoTensor
  #   tensor_values = '0 0 0 0 0 0'
  #   tensor_name = eigenstrain_mat
  #   # outputs = exodus
  # [../]
  [./eigenstrain_bubble]
    type = GenericConstantRankTwoTensor
    tensor_values = '0.05 0.05 0.05 0 0 0' # Pgb / (Bgb*E0 * cgbeq)
    tensor_name = eigenstrain_bub
    # outputs = exodus
  [../]
  [./eigenstrain_xx]
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'xx'
    tensors = 'eigenstrain_bub'
    weights = 'hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    # outputs = exodus
    # base_name =
  [../]
  [./eigenstrain_xy]
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'xy'
    tensors = 'eigenstrain_bub'
    weights = 'hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    # outputs = exodus
    # base_name =
  [../]
  [./eigenstrain_yy]
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'yy'
    tensors = 'eigenstrain_bub'
    weights = 'hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    # outputs = exodus
    # base_name =
  [../]
  [./strain_xx] # ComputeVariableEigenstrain
    type = ComputeSmallStrain
    displacements = 'dx_xx dy_xx'
    eigenstrain_names = 'eigenstrain_aeh'
    base_name = xx
  [../]
  [./strain_yy]
    type = ComputeSmallStrain
    displacements = 'dx_yy dy_yy'
    eigenstrain_names = 'eigenstrain_aeh'
    base_name = yy
  [../]
  [./strain_xy]
    type = ComputeSmallStrain
    displacements = 'dx_xy dy_xy'
    eigenstrain_names = 'eigenstrain_aeh'
    base_name = xy
  [../]

  [./ElasticityTensor_polyGr_bub_composite_xx]
    type = CompositeElasticityTensor
    block = 0
    tensors = 'Cijkl_polyGr Cijkl_bub'
    weights = 'hm            hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    base_name = xx
  [../]
  [./ElasticityTensor_polyGr_bub_composite_xy]
    type = CompositeElasticityTensor
    block = 0
    tensors = 'Cijkl_polyGr Cijkl_bub'
    weights = 'hm            hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    base_name = xy
  [../]
  [./ElasticityTensor_polyGr_bub_composite_yy]
    type = CompositeElasticityTensor
    block = 0
    tensors = 'Cijkl_polyGr Cijkl_bub'
    weights = 'hm            hb'
    args = 'etab0 etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9'
    base_name = yy
  [../]
[]

[AuxKernels]
  [./BndsCalc]
    type = BndsCalcAux
    variable = bnds
    v = 'etam0 etam1 etam2 etam3 etam4 etam5 etam6 etam7 etam8 etam9 etab0' # by defualt takes grains
    execute_on = 'timestep_end'
  [../]
  # [./elastic_strain11]
  #   type = RankTwoAux
  #   variable = elastic_strain11
  #   rank_two_tensor = xx_elastic_strain
  #   index_i = 0
  #   index_j = 0
  #   execute_on = timestep_end
  # [../]
  # [./elastic_strain22]
  #   type = RankTwoAux
  #   variable = elastic_strain22
  #   rank_two_tensor = xx_elastic_strain
  #   index_i = 1
  #   index_j = 1
  #   execute_on = timestep_end
  # [../]
  # [./elastic_strain12]
  #   type = RankTwoAux
  #   variable = elastic_strain12
  #   rank_two_tensor = xx_elastic_strain
  #   index_i = 0
  #   index_j = 1
  #   execute_on = timestep_end
  # [../]
  # [./unique_grains]
  #   type = FeatureFloodCountAux
  #   variable = unique_grains
  #   execute_on = timestep_end
  #   flood_counter = grain_tracker
  #   field_display = UNIQUE_REGION
  # [../]
  # [./var_indices]
  #   type = FeatureFloodCountAux
  #   variable = var_indices
  #   execute_on = timestep_end
  #   flood_counter = grain_tracker
  #   field_display = VARIABLE_COLORING
  # [../]

  [./C1111]
    type = RankFourAux
    variable = C1111
    rank_four_tensor = elasticity_tensor
    index_l = 0
    index_j = 0
    index_k = 0
    index_i = 0
    execute_on = timestep_end
  [../]
  [./C1122]
    type = RankFourAux
    variable = C1122
    rank_four_tensor = elasticity_tensor
    index_l = 0
    index_j = 0
    index_k = 1
    index_i = 1
    execute_on = timestep_end
  [../]
  [./C1212]
    type = RankFourAux
    variable = C1212
    rank_four_tensor = elasticity_tensor
    index_l = 0
    index_j = 1
    index_k = 0
    index_i = 1
    execute_on = timestep_end
  [../]
  [./C2211]
    type = RankFourAux
    variable = C2211
    rank_four_tensor = elasticity_tensor
    index_l = 1
    index_j = 1
    index_k = 0
    index_i = 0
    execute_on = timestep_end
  [../]
  [./C2222]
    type = RankFourAux
    variable = C2222
    rank_four_tensor = elasticity_tensor
    index_l = 1
    index_j = 1
    index_k = 1
    index_i = 1
    execute_on = timestep_end
  [../]
[]

[Postprocessors]
  [./dofs]
    type = NumDOFs
  [../]
  [./dt]
    type = TimestepSize
  [../]
  [./run_time]
    type = PerfGraphData
    section_name = "Root"
    data_type = total
  [../]
  [./bnd_length]
    type = GrainBoundaryArea
  [../]

  [./H1111]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xx
    row = xx
    column = xx
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'timestep_end'
    outputs = 'exodus csv console'
  [../]
  [./H1122]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xx
    row = xx
    column = yy
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'timestep_end'
    outputs = 'exodus csv console'
  [../]
  [./H2222]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xx
    row = yy
    column = yy
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'timestep_end'
    outputs = 'exodus csv console'
  [../]
  [./H2211]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xy # use xx or yy?
    row = yy
    column = xx
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'initial timestep_end'
    outputs = 'exodus csv console'
  [../]
  [./H1212]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xx # use xy?
    row = xy
    column = xy
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'timestep_end'
    outputs = 'exodus csv console'
  [../]

  [./feature_counter]
    type = FeatureFloodCount
    variable = etab0
    threshold = 0.5
    compute_var_to_feature_map = true
    execute_on = 'initial timestep_end'
  [../]
  [./Volume]
    type = VolumePostprocessor
    execute_on = 'initial'
  [../]
  [./volume_fraction]
    type = FeatureVolumeFraction
    mesh_volume = Volume
    feature_volumes = feature_volumes
    execute_on = 'initial timestep_end'
  [../]
[]

[VectorPostprocessors]
  [./feature_volumes]
    type = FeatureVolumeVectorPostprocessor
    flood_counter = feature_counter
    execute_on = 'initial timestep_end'
    single_feature_per_element = true
    # output_centroids = true
    # boundary = 10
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
    dt = 20 # 0.5
    growth_factor = 1.2
    cutback_factor = 0.8
    optimal_iterations = 8
  [../]
  # [./Adaptivity]
  #   initial_adaptivity = 2
  #   refine_fraction = 0.8
  #   coarsen_fraction = 0.05
  #   max_h_level = 4 #  4 works
  # [../]
[]

[Adaptivity]
  marker = combo
  initial_steps = 3
  max_h_level = 4 #4 works

  [./Indicators]
    # [./GJI_cg]
    #  type = GradientJumpIndicator
    #  variable = rhog / cg
    # [../]
    [./GJI_etab0]
     type = GradientJumpIndicator
     variable = etab0
    [../]
    [./GJI_etam0]
     type = GradientJumpIndicator
     variable = etam0
    [../]
    [./GJI_etam1]
     type = GradientJumpIndicator
     variable = etam1
    [../]
    [./GJI_etam2]
     type = GradientJumpIndicator
     variable = etam2
    [../]
    [./GJI_etam3]
     type = GradientJumpIndicator
     variable = etam3
    [../]
    [./GJI_etam4]
     type = GradientJumpIndicator
     variable = etam4
    [../]
    [./GJI_etam5]
     type = GradientJumpIndicator
     variable = etam5
    [../]
    [./GJI_etam6]
     type = GradientJumpIndicator
     variable = etam6
    [../]
    [./GJI_etam7]
     type = GradientJumpIndicator
     variable = etam7
    [../]
    [./GJI_etam8]
     type = GradientJumpIndicator
     variable = etam8
    [../]
    [./GJI_etam9]
     type = GradientJumpIndicator
     variable = etam9
    [../]
  [../]

  [./Markers]
    # [./EFM_cg]
    #   type = ErrorFractionMarker
    #   coarsen = 0.05
    #   refine = 0.5
    #   indicator = GJI_cg
    # [../]
    [./EFM_etab0]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etab0
    [../]
    [./EFM_etam0]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam0
    [../]
    [./EFM_etam1]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam1
    [../]
    [./EFM_etam2]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam2
    [../]
    [./EFM_etam3]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam3
    [../]
    [./EFM_etam4]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam4
    [../]
    [./EFM_etam5]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam5
    [../]
    [./EFM_etam6]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam6
    [../]
    [./EFM_etam7]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam7
    [../]
    [./EFM_etam8]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam8
    [../]
    [./EFM_etam9]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_etam9
    [../]
    [./combo]
      type = ComboMarker
      markers = 'EFM_etab0 EFM_etam0 EFM_etam1 EFM_etam2 EFM_etam3 EFM_etam4 EFM_etam5 EFM_etam6 EFM_etam7 EFM_etam8 EFM_etam9' # EFM_cg'
    [../]
  [../]
[]

[Outputs]
  execute_on = 'timestep_end'
  exodus = true
  csv = true
  checkpoint = true
[]
