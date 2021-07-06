[Mesh]
  type = GeneratedMesh
  dim = 2
  nx = 20
  ny = 20
  nz = 0
  xmax = 100
  xmin = 0
  ymax = 100
  ymin = 0
  zmax = 0
  zmin = 0
  elem_type = QUAD4
  # uniform_refine = 2
[]

# [GlobalParams]
#   radius = 20.0
#   int_width = 4.0
#   x1 = 0
#   y1 = 0
# []

[Variables]
  [./cG]
  [../]
  [./wG]
  [../]
  [./eta]
  [../]
  [./cGm] # m - matrix
  [../]
  [./cGb] # b - bubble
  [../]
  [./disp_x]
  [../]
  [./disp_y]
  [../]
  [./dx_xx] # chix_xx corrector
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
  [./fchem]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./felas]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./sigma11]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./sigma22]
    order = CONSTANT
    family = MONOMIAL
  [../]
  [./e11]
    order = CONSTANT
    family = MONOMIAL
  [../]
  # [./e12]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./e22]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./e_el11]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./e_el12]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./e_el22]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  # [./eigen_strain00]
  #   order = CONSTANT
  #   family = MONOMIAL
  # [../]
  [./psi]
    order = CONSTANT
    family = MONOMIAL
  [../]
[]

[BCs]
  [./Periodic]
    [./All]
      variable = 'eta wG cG cGm cGb disp_x disp_y dx_xx dx_yy dx_xy dy_xx dy_yy dy_xy'
      auto_direction = 'x y'
    [../]
  [../]
  [./y_displ_top]
    type = DirichletBC
    variable = disp_y
    boundary = top
    value = 0 # -50 in original
  [../]
  [./x_anchor_left_right]
    type = DirichletBC
    variable = disp_x
    boundary = 'left right'
    value = 0.0
  [../]
  [./y_anchor_bottom]
    type = DirichletBC
    variable = disp_y
    boundary = 'bottom'
    value = 0.0
  [../]


  [./dy_xx_top]
    type = DirichletBC
    variable = dy_xx
    boundary = 'top'
    value = 0 # -50 in original
  [../]
  [./dy_yy_top]
    type = DirichletBC
    variable = dy_yy
    boundary = 'top'
    value = 0 # -50 in original
  [../]
  [./dy_xy_top]
    type = DirichletBC
    variable = dy_xy
    boundary = 'top'
    value = 0 # -50 in original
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
  [./dy_xx_bottom]
    type = DirichletBC
    variable = dy_xx
    boundary = 'bottom'
    value = 0.0
  [../]
  [./dy_yy_bottom]
    type = DirichletBC
    variable = dy_yy
    boundary = 'bottom'
    value = 0.0
  [../]
  [./dy_xy_bottom]
    type = DirichletBC
    variable = dy_xy
    boundary = 'bottom'
    value = 0.0
  [../]
[]

[ICs]
  # [./w]
  #   type = SmoothCircleIC
  #   variable = w
  #   # note w = A*(c-cleq), A = 1.0, cleq = 0.0 ,i.e., w = c (in the matrix/liquid phase)
  #   outvalue = 0
  #   invalue = 0
  # [../]
  [./eta]
    type = SpecifiedSmoothCircleIC # MultiSmoothCircleIC
    variable = eta
    invalue = 1.0
    outvalue = 0.0
    int_width = 4
    x_positions = '25 25  75  75'
    y_positions = '25 75  25  75'
    z_positions = '0 0 0 0'
    radii = '12.5 12.5 12.5 12.5'
  [../]
  [./cGm]
    type = ConstantIC
    variable = cGm
    value = 1
  [../]
  [./cGb]
    type = ConstantIC
    variable = cGb
    value = 0
  [../]
  [./cG]
    type = SpecifiedSmoothCircleIC # MultiSmoothCircleIC
    variable = cG
    invalue = 1.0
    outvalue = 0.01
    int_width = 4
    x_positions = '25 25  75  75'
    y_positions = '25 75  25  75'
    z_positions = '0 0 0 0'
    radii = '12.5 12.5 12.5 12.5'
  [../]
[]

[Kernels]
  [./cG_timeDerv]
    type = CoupledTimeDerivative
    variable = wG
    v = cG
  [../]
  [./cG_splitCH]
    type = KKSSplitCHCRes
    variable = cG
    ca       = cGm
    # cb       = cGb
    fa_name  = fm
    # fb_name  = fb
    # h_name = hm
    w        = wG
    # args_a   = 'c3m'
  [../]
  [./wG_splitCH]
    type = SplitCHWRes
    mob_name = M
    variable = wG
  [../]

  # pointwise equality of chemical potentials
  [./wG_two-phase_constr]
    type = KKSPhaseChemicalPotential
    variable = cGm
    cb       = cGb
    fa_name  = fm
    fb_name  = fb
    # args_a   = 'c3m'
    # args_b   = 'c3i'
  [../]
  # enforce total conc. c2 = hm(eta)*c2m + hb(eta)*c2b
  # [./cG_phase-conc_constr]
  #   type = KKSMultiPhaseConcentration
  #   variable = cGb
  #   cj = 'cGm cGb'
  #   hj_names = 'hm hb'
  #   etas = 'eta eta'
  #   c = cG
  # [../]
  # enforce total conc. c2 = hm(eta)*c2m + hb(eta)*c2b
  [./cG_phase-conc_constr] # difference b/w KKSMultiPhaseConcentration and KKSPhaseConcentration?
    type = KKSPhaseConcentration
    variable = cGb
    ca = cGm
    c = cG
    eta = eta
    h_name = hb
  [../]

  [./detadt]
    type = TimeDerivative
    variable = eta
  [../]
  [./ACInterface]
    type = ACInterface
    variable = eta
    kappa_name = kappa
    mob_name = L
  [../]
  # [./ACBulkF]
  #   type = KKSMultiACBulkF
  #   variable  = eta
  #   Fj_names  = 'fm fb'
  #   hj_names  = 'hm hb'
  #   gi_name   = g_norm
  #   eta_i     = eta
  #   wi        = 0.1
  #   args      = 'cGm cGb'
  # [../] # KKS model difference b/w using KKSMultiACBulkF and KKSACBulkF
  [./ACBulkF]
    type = KKSACBulkF  # Check what g function is being used! w = 16*0.1?
    variable = eta
    fa_name = fm
    fb_name = fb
    g_name = g_norm
    h_name = hb
    w = 1
    args = 'cGm cGb'
  [../]
  # [./ACBulkC]
  #   type = KKSMultiACBulkC
  #   variable  = eta
  #   Fj_names  = 'fm fb'
  #   hj_names  = 'hm hb'
  #   cj_names  = 'cGm cGb'
  #   eta_i     = eta
  #   # args      = 'c3m c3i c3p'
  # [../]
  [./ACBulkC] # KKS model difference b/w using KKSMultiACBulkF and KKSACBulkF ?
    type = KKSACBulkC
    variable = eta
    ca = cGm
    cb = cGb
    fa_name = fm
    h_name = hb
  [../]

  [./ACBulkEl] #This adds df_el/deta for strain interpolation
    type = AllenCahn
    variable = eta
    f_name = felas_mat
    args = 'cGb'
  [../]
  [./TensorMechanics]
    displacements = 'disp_x disp_y'
    eigenstrain_names = 'eigenstrain'
  [../]

  [./div_x_xx]
    type = StressDivergenceTensors
    component = 0 # this defines x dir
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

[AuxKernels]
  [./chem_free_energy]
    variable = fchem
    type = KKSGlobalFreeEnergy
    fa_name = fm
    fb_name = fb
    h_name = hb
    g_name = g_norm
    w = 1.0
  [../]
  [./elas_free_energy]  # Can I use this for conc var to get smooth property?
    type = MaterialRealAux
    variable = felas
    property = felas_mat
    execute_on = timestep_end
  [../]
  [./psi_potential]
    variable = psi
    type = ParsedAux
    args = 'fchem wG cG felas sigma11 e11'
    function = 'fchem - wG*cG + felas - sigma11*e11' # check with Larry
  [../]

  [./matl_sigma11]
    type = RankTwoAux
    rank_two_tensor = stress
    index_i = 0
    index_j = 0
    variable = sigma11
  [../]
  [./matl_sigma22]
    type = RankTwoAux
    rank_two_tensor = stress
    index_i = 1
    index_j = 1
    variable = sigma22
  [../]
  [./matl_e11]
    type = RankTwoAux
    rank_two_tensor = total_strain
    index_i = 0
    index_j = 0
    variable = e11
  [../]
[]

[Materials]
  [./constants]
    type = GenericConstantMaterial
  # prop desc =  'grad_coeff mob  barrier_ht  eigen_strain  GB_eq_conc GB_pressure GB_bulk_mod  GB_poisson'
    prop_names = 'kappa L M  W  cGbeq  cGmeq  km  kb  e0   Pbub  Bbub  E0  nubub'
    prop_values = '20   1  1 1    1       0  1   1   0.05  0.15   50  0.1  0.125'
    # units    =  'x   x  x   -     -   GPa   GPa   - '
  [../]
  [./g_moose]
    type = BarrierFunctionMaterial
    eta = eta
    g_order = SIMPLE
    function_name = g_moose # g = eta^2*(1-eta)^2
     # well_only = true
  [../]
  [./g_normalized]
    type = DerivativeParsedMaterial
    f_name = g_norm
    args = 'eta'
    function = '16.0 * g_moose'
    material_property_names = 'g_moose(eta)'
    derivative_order = 2
    outputs = exodus
     # well_only = true
  [../]
  [./h_bubble]
    type = SwitchingFunctionMaterial
    function_name = hb
    h_order = HIGH
    eta = eta
  [../]
  [./h_matrix]
    type = DerivativeParsedMaterial
    f_name = hm
    args = 'eta'
    material_property_names = 'hb(eta)'
    function = '1.0 - hb'
    derivative_order = 2
  [../]

  [./f_matrix]
    type = DerivativeParsedMaterial
    f_name = fm
    function = 'km*(cGm-cGmeq)^2'
    material_property_names = 'km cGmeq'
    args = 'cGm'
    derivative_order = 2
    outputs = exodus
  [../]
  [./f_bubble]
    type = DerivativeParsedMaterial
    f_name = fb
    function = 'kb*(cGb-cGbeq)^2'
    material_property_names = 'kb cGbeq'  # did not warn me when kb and kb not derined!
    args = 'cGb'
    derivative_order = 2
    outputs = exodus
  [../]

  [./elasticity_tensor_bulk]
    type = ComputeElasticityTensor
    base_name = Cmijkl
    # C_ijkl = '299 59 30 231 144 364 100 150 132' # See Shenyang for U-Mo
    C_ijkl = '101.5   48.7   48.7   101.5   48.7  101.5    26.4   26.4   26.4' #BCC UMo, FY20 USHPRR
            # C1111  C1122  C1133  C2222  C2233  C3333    C2323   C1313  C1212
            #  c11   c12  c13=c12 c22=c11 c23=c12 c33=c11 c44   c55=c44 c66=c44'
    fill_method = symmetric9
    # base_name =
  [../]
  [./elasticity_tensor_bubble]
    type = ComputeElasticityTensor
    base_name = Cbijkl
    C_ijkl = '90 30 30 90 30 90 30 30 30' # See Shenyang for U-Mo
    fill_method = symmetric9
    # base_name =
  [../]
  [./elasticity_tensor_interp] # What interpolation scheme does it use?
    type = CompositeElasticityTensor
    tensors = 'Cmijkl   Cbijkl'
    weights = 'hm       hb' # define these!
    args = 'eta'
    # base_name =
  [../]
  [./stress]
    type = ComputeLinearElasticStress
  [../]
  [./eigenstrain_matrix]
    type = GenericConstantRankTwoTensor
    tensor_values = '0 0 0 0 0 0'
    tensor_name = eigenstrain_mat
    # outputs = exodus
  [../]
  [./eigenstrain_bubble]
    type = GenericConstantRankTwoTensor
    tensor_values = '0.05 0.05 0.05 0 0 0' # Pgb / (Bgb*E0 * cgbeq)
    tensor_name = eigenstrain_bub
    # outputs = exodus
  [../]
  [./weight_bubble]
    type = DerivativeParsedMaterial
    function = 'cGb*hb'
    f_name = weight_bub
    args = 'cGb eta'
    material_property_names = 'hb(eta) cGbeq'
  [../]
  [weight_matrix]
    type = DerivativeParsedMaterial
    function = 'hm'
    f_name = weight_mat
    args = 'eta'
    material_property_names = 'hm(eta)'
    # outputs = exodus
  [../]
  [./eigenstrain_composite]
    type = CompositeEigenstrain
    args = 'eta cGb'
    tensors = 'eigenstrain_mat eigenstrain_bub'
    weights = 'weight_mat      weight_bub'
    eigenstrain_name = eigenstrain
    outputs = exodus
  [../]
  [./elastic_strain] # redundant if [Modules/TensorMechanics/Master action is used
    type = ComputeSmallStrain
    # block = 0
    displacements = 'disp_x disp_y'
    eigenstrain_names = 'eigenstrain'
  [../]
  [./elastic_free_energy]
    type = ElasticEnergyMaterial
    f_name = felas_mat
    args = 'eta cGb' # kks_mechanics_KHS used only 'eta'
    outputs = exodus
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

  [./eigenstrain_xx] # Different from ComputeVariableEigenstrain used for Multicomponent UMo old system in Jan
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'xx'
    tensors = 'eigenstrain_mat  eigenstrain_bub'
    weights = 'weight_mat       weight_bub'
    args = 'eta cGb'
    outputs = exodus
    # base_name =
  [../]
  [./eigenstrain_xy] # Will this be used for both disp and AEH?
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'xy'
    tensors = 'eigenstrain_mat  eigenstrain_bub'
    weights = 'weight_mat       weight_bub'
    args = 'eta cGb'
    outputs = exodus
    # base_name =
  [../]
  [./eigenstrain_yy] # Will this be used for both disp and AEH?
    type = CompositeEigenstrain
    eigenstrain_name = 'eigenstrain_aeh'
    base_name = 'yy'
    tensors = 'eigenstrain_mat  eigenstrain_bub'
    weights = 'weight_mat       weight_bub'
    args = 'eta cGb'
    outputs = exodus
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

  [./ElasticityTensor_bulk_AEH_xx] # ComoputeElasticityTensor, CompositeElasticityTensor
    type = CompositeElasticityTensor
    tensors = 'Cmijkl   Cbijkl'
    weights = 'hm    hb'
    args = 'eta'
    base_name = xx
  [../]
  [./ElasticityTensor_AEH_xy]
    type = CompositeElasticityTensor
    tensors = 'Cmijkl   Cbijkl'
    weights = 'hm    hb'
    args = 'eta'
    base_name = xy
  [../]
  [./ElasticityTensor_AEH_yy]
    type = CompositeElasticityTensor
    tensors = 'Cmijkl   Cbijkl'
    weights = 'hm    hb'
    args = 'eta'
    base_name = yy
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
    execute_on = 'initial timestep_end'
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
    execute_on = 'initial timestep_end'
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
    execute_on = 'initial timestep_end'
    outputs = 'exodus csv console'
  [../]
  [./H2211]
    type = AsymptoticExpansionHomogenizationElasticConstants
    base_name = xy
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
    base_name = xx
    row = xy
    column = xy
    dx_xx = dx_xx
    dy_xx = dy_xx
    dx_yy = dx_yy
    dy_yy = dy_yy
    dx_xy = dx_xy
    dy_xy = dy_xy
    execute_on = 'initial timestep_end' # is both needed?
    outputs = 'exodus csv console'
  [../]
  # [./H1212_xy]
  #   type = AsymptoticExpansionHomogenizationElasticConstants
  #   base_name = xy
  #   row = xy
  #   column = xy
  #   dx_xx = dx_xx
  #   dy_xx = dy_xx
  #   dx_yy = dx_yy
  #   dy_yy = dy_yy
  #   dx_xy = dx_xy
  #   dy_xy = dy_xy
  #   execute_on = 'initial timestep_end' # is both needed?
  #   outputs = 'exodus csv console'
  # [../]
[]

# [Postprocessors] # Fraom kks_mechanics_KHS.i
#   [./e11_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = e11
#   [../]
#   [./e11_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = e11
#   [../]
#   [./s11_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = sigma11
#   [../]
#   [./s22_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = sigma22
#   [../]
#   [./s33_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = sigma33
#   [../]
#   [./s11_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = sigma11
#   [../]
#   [./s22_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = sigma22
#   [../]
#   [./s33_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = sigma33
#   [../]
#   [./f_el_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = f_el
#   [../]
#   [./f_el_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = f_el
#   [../]
#   [./f_c_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = Fglobal
#   [../]
#   [./f_c_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = Fglobal
#   [../]
#   [./chem_pot_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = w
#   [../]
#   [./chem_pot_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = w
#   [../]
#   [./psi_alpha]
#     type =  SideAverageValue
#     boundary = left
#     variable = psi
#   [../]
#   [./psi_beta]
#     type =  SideAverageValue
#     boundary = right
#     variable = psi
#   [../]
#   [./total_energy]
#     type = ElementIntegralVariablePostprocessor
#     variable = Fglobal
#   [../]
#   # Get simulation cell size from postprocessor
#   [./volume]
#     type = ElementIntegralMaterialProperty
#     mat_prop = 1
#   [../]
#   [./psi_eq_int]
#     type = FunctionValuePostprocessor
#     function = psi_eq_int
#   [../]
#   [./psi_int]
#     type = ElementIntegralVariablePostprocessor
#     variable = psi
#   [../]
#   [./gamma]
#     type = FunctionValuePostprocessor
#     function = gamma
#   [../]
#   [./int_position]
#     type = FindValueOnLine
#     start_point = '-10 0 0'
#     end_point = '10 0 0'
#     v = eta
#     target = 0.5
#   [../]
# []

# [Executioner] # From kks_mechanics_KHS.i
#   type = Transient
#   solve_type = 'PJFNK'
#   petsc_options_iname = '-pc_type -sub_pc_type   -sub_pc_factor_shift_type'
#   petsc_options_value = 'asm       ilu            nonzero'
#
#   l_max_its = 30
#   nl_max_its = 10
#   l_tol = 1.0e-4
#   nl_rel_tol = 1.0e-8
#   nl_abs_tol = 1.0e-11
#   num_steps = 200
#
#   [./TimeStepper]
#     type = SolutionTimeAdaptiveDT
#     dt = 0.5
#   [../]
# []

[Preconditioning]
  [./SMP]
    type = SMP
    full = true
  [../]
[]
#
# [Executioner]
#   type = Transient
#   scheme = bdf2
#   solve_type = NEWTON
#
#   l_max_its = 15
#   l_tol = 1e-3
#   nl_max_its = 15
#   nl_rel_tol = 1e-8
#   nl_abs_tol = 1e-8
#
#   num_steps = 5
#   dt = 10.0
# []
#
# [Outputs]
#   exodus = true
#   csv = true
#   execute_on = 'TIMESTEP_END'
# []


[Executioner]
  type = Transient
  solve_type = 'PJFNK'
  petsc_options_iname = '-pc_type -sub_pc_type   -sub_pc_factor_shift_type'
  petsc_options_value = 'asm       ilu            nonzero'
  l_max_its = 20 #30
  nl_max_its = 10
  l_tol = 1.0e-4
  nl_rel_tol = 1.0e-10
  nl_abs_tol = 1.0e-11

  num_steps = 5000
  dtmin = 1e-8
  # dt = 0.05
  [./TimeStepper]
     type = IterationAdaptiveDT
     dt = 1e-1
     cutback_factor = 0.75
     growth_factor = 1.10 # 1.05
     optimal_iterations = 6
     iteration_window = 1
     linear_iteration_ratio = 100
   [../]
[]

[Adaptivity]
  marker = combo
  initial_steps = 2
  max_h_level = 2

  [./Indicators]
    [./GJI_cG]
     type = GradientJumpIndicator
     variable = cG
    [../]
    [./GJI_eta]
     type = GradientJumpIndicator
     variable = eta
    [../]
  [../]
  [./Markers]
    [./EFM_cG]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_cG
    [../]
    [./EFM_eta]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_eta
    [../]
    [./combo]
      type = ComboMarker
      markers = 'EFM_eta EFM_cG'
    [../]
  [../]
[]

[Outputs]
  # execute_on = 'TIMESTEP_END'
  exodus = true
  csv = true
  checkpoint = true
[]
