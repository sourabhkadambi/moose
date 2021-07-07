
[Mesh] # do: planar GB
  type = GeneratedMesh
  dim = 2
  nx = 128
  ny = 4
  xmax = 64 # domain size
  ymax = 2
  elem_type = QUAD4
  uniform_refine = 1
[]

[Variables]
  [./cB]
    order = THIRD
    family = HERMITE
  [../]
  [./cV]
    order = THIRD
    family = HERMITE
  [../]
  [./eta]
    order = FIRST
    family = LAGRANGE
  [../]
[]

# [AuxVariables]
#   [./JBB]
#     order = THIRD
#     family = HERMITE
#   [../]
#   [./JBV]
#     order = THIRD
#     family = HERMITE
#   [../]
#   [./JVV]
#     order = THIRD
#     family = HERMITE
#   [../]
#   [./JVB]
#     order = THIRD
#     family = HERMITE
#   [../]
#   [./PV]
#     order = THIRD
#     family = HERMITE
#   [../]
#   [./SV]
#     order = THIRD
#     family = HERMITE
#   [../]
# []


[Functions]
  [./ic_func_eta]
    type = ParsedFunction
    vars = 'kappa   mu'
    vals = '40      1'
    #value = 'r:=sqrt((x-200)^2+(y-200)^2);0.5*(1.0-tanh((r-44)*sqrt(mu/2.0/kappa)))'
    value = '0.5*(1.0+tanh((x-32)*sqrt(mu/2.0/kappa)))'
  [../]
[]

[ICs]
  [./ic_cB]
    type = ConstantIC
    variable = cB
    value = 0.1
  [../]
  [./ic_cV]
    type = ConstantIC
    variable = cV
    value = 2e-11 # 2e-11
  [../]
  [./eta]
    type = FunctionIC
    variable = eta
    function = ic_func_eta
  [../]
[]

[BCs]
  # [./Periodic]
  #   [./All]
  #     auto_direction = 'x y'
  #   [../]
  # [../]
[]

[Kernels] # I need CahnHilliard kernel to act in coupled way similar to MatDiffusion.
# This will allow free energy to be phase specific and model thermodynamics of GB segregation
  [./cB_dot]
    type = TimeDerivative
    variable = cB
  [../]
  [./flux_B_direct]
    type = MyGen1CahnHilliard # MyCahnHilliard
    variable = cB
    # v = cB
    mob_name = effLBBthetaB  # thetaB = dmuBA/dcB; therm. factor
    f_name = ftotal
    args = 'eta cV'
    # save_in = JBB
  [../]
  # [./flux_B_cross_V]
  #   type = MyCahnHilliard
  #   variable = cB
  #   v = cV
  #   mob_name = effLBVthetaV  # thetaV = dmuV/dcV
  #   f_name = ftotal
  #   args = 'eta cB' # correct?
  #   # save_in = JBV
  # [../]

  [./cV_dot]
    type = TimeDerivative
    variable = cV
  [../]
  [./flux_V_direct]
    type = MyGen1CahnHilliard
    variable = cV
    # v = cV
    mob_name = effLVVthetaV
    f_name = ftotal
    args = 'eta cB'
    # save_in = JVV
  [../]
  # [./flux_V_cross_B]
  #   type = MyCahnHilliard
  #   variable = cV
  #   v = cB
  #   mob_name = effLVBthetaB
  #   f_name = ftotal
  #   args = 'eta cV' # cB or cv ? correct?
  #   # save_in = JVB
  # [../]

  [./source_V]
    type = MaskedBodyForce # works for wV = k*(rhoV-0)
    variable = cV
    value = 1e-3 # 3.5e-3
    mask = g_bulk # '1.0' # identical to BodyForce
    args = 'eta'
    # mask = g_bulk
    # args = eta
    # save_in = PV
  [../]
  # GrandPotentialGBSink: mask*sink_strength*(cV - cV0gb)
  [./sink_V]
    type = MaskedBodyForce
    variable = cV
    value = -1e-3 # -1e-2
    mask = g_gb
    args = 'eta'
    # save_in = SV
  [../]

  [./AC_bulk]
    type = AllenCahn
    variable = eta
    f_name = ftotal
    args = 'cB cV eta'
  [../]
  [./AC_int]
    type = ACInterface
    variable = eta
    kappa_name = kappa
  [../]
  [./eta_dot]
    type = TimeDerivative
    variable = eta
  [../]
[]

# grad CB = -(dAV/dBV - dAI/dBI) * grad CV (or grad CI) # verified!
[Materials]
  [./constants]
    type = GenericConstantMaterial
    prop_names  = 'kappa dAV    dBV       L      corrV  '
    prop_values = '20     1     2        0.1     0    '
  [../]
  # [./lattice_diffusion_constraint]
  #   type = DerivativeParsedMaterial
  #   f_name = cA
  #   function = '1.0-cB'
  #   args = 'cB'
  #   # derivative_order = 3
  #   outputs = 'exodus'
  # [../]

# Manning relation with concentration independent diffusivity/ partial diffusivity??? (ckeck)
# From Piochaud thesis: function of tracer diffusions, which depend on V concentration (chem. pot. here)
# ... Allnatt, Einstein and tracer diffusion equations
  [./LV_AA]
    type = DerivativeParsedMaterial
    f_name = LV_AA
    function = '(1-cB)*dAV*cV*(1 + (corrV*(1-cB)*dAV)/((1-cB)*dAV+cB*dBV))' # (dAV*cV) = trDV_A
    material_property_names = 'dAV dBV corrV'
    args = 'cB cV'
    # derivative_order = 2
    outputs = 'exodus '
  [../]
  [./LV_AB]
    type = DerivativeParsedMaterial
    f_name = LV_AB
    function = '(1-cB)*dAV*cV*(0 + (corrV*cB*dBV)/((1-cB)*dAV+cB*dBV))'
    material_property_names = 'dAV dBV corrV'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]
  [./LV_BA]
    type = DerivativeParsedMaterial
    f_name = LV_BA
    function = 'cB*dBV*cV*(0 + (corrV*(1-cB)*dAV)/((1-cB)*dAV+cB*dBV))'
    material_property_names = 'dAV dBV corrV'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]
  [./LV_BB]
    type = DerivativeParsedMaterial
    f_name = LV_BB
    function = 'cB*dBV*cV*(1 + (corrV*cB*dBV)/((1-cB)*dAV+cB*dBV))'
    material_property_names = 'dAV dBV corrV'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]

  [./effLBBthetaB]
    type = DerivativeParsedMaterial
    f_name = effLBBthetaB
    function = '((LV_BB) - cB*(LV_BA+LV_BB))' # dBV*cV same as ldrd. same as Gary Was
    material_property_names = 'LV_BB LV_BA'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]
  [./effLBVthetaV]
    type = DerivativeParsedMaterial
    f_name = effLBVthetaV
    function = '-(LV_BA+LV_BB)' # -cB*dBV  same as ldrd. same as Gary Was
    material_property_names = 'LV_BB LV_BA'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]
  [./effLVVthetaV]
    type = DerivativeParsedMaterial
    f_name = effLVVthetaV
    function = '(LV_AA+LV_AB + LV_BA+LV_BB)' # dBV*cB + dAV*cA same as ldrd, same as Gary Was
    material_property_names = 'LV_AA LV_BB LV_AB LV_BA'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]
  [./effLVBthetaB]
    type = DerivativeParsedMaterial
    f_name = effLVBthetaB
    function = '(-(LV_BA+LV_BB) + cB*(LV_AA+LV_AB + LV_BA+LV_BB))' # cV*dAV - cV*dBV  same as ldrd. same as Gary Was
    material_property_names = 'LV_AA LV_BB LV_AB LV_BA'
    args = 'cB cV'
    # derivative_order = 2
    outputs =  'exodus '
  [../]

  [./double_well_barrier_func]
    type = BarrierFunctionMaterial
    eta = eta
    g_order = SIMPLE
    function_name = g_dw # g = eta^2*(1-eta)^2
  [../]
  [./gb_switching_func]
    type = DerivativeParsedMaterial
    f_name = g_gb
    args = 'eta'
    material_property_names = 'g_dw(eta)'
    function = '16.0 * g_dw'
    # derivative_order = 2
    # outputs = 'exodus csv'
  [../]
  [./grain_switching_func]
    type = DerivativeParsedMaterial
    f_name = g_bulk
    args = 'eta'
    material_property_names = 'g_gb(eta)'
    function = '1-g_gb' # '1.0 - 16.0 * g'
    # derivative_order = 2
    # outputs = 'exodus csv'
  [../]

  [./total_free_energy]
    type = DerivativeParsedMaterial
    f_name = ftotal
    args = 'cB cV eta'
    material_property_names = 'g_bulk(eta) g_gb(eta)'
    constant_names = 'kB kV cBeq cVeq Wg'
    constant_expressions = '0.5 0.5 0.1 2e-11 1.0'
    function = 'kB*(cB-cBeq)^2 + kV*(cV-cVeq)^2 + Wg*g_gb'
    # derivative_order = 2
    outputs = 'exodus'
  [../]

# Can't use this until I have offdiagonal CahnHilliard kernel
  # [./bulk_free_energy]
  #   type = DerivativeParsedMaterial
  #   f_name = fchem_b
  #   args = 'cB cV'
  #   constant_names =       'kBb  kVb  cBbeq cVbeq'
  #   constant_expressions = '0.5  0.5   0.1    2e-11 '  # 2e-11
  #   function = 'kBb*(cB-cBbeq)^2 + kVb*(cV-cVbeq)^2'
  #   # derivative_order = 2
  #   outputs = exodus
  # [../]
  # [./gb_free_energy]
  #   type = DerivativeParsedMaterial
  #   f_name = fchem_g
  #   args = 'cB cV'
  #   constant_names =       'Wg  kBg  kVg  cBgeq cVgeq'
  #   constant_expressions = '1   0.5  0.5   0.1    2e-11'   # 2e-11
  #   function = 'Wg + kBg*(cB-cBgeq)^2 + kVg*(cV-cVgeq)^2'
  #   # derivative_order = 2
  #   outputs = exodus
  # [../]
  # [./total_free_energy]
  #   type = DerivativeParsedMaterial
  #   f_name = ftotal
  #   args = 'cB cV eta'
  #   material_property_names = 'g_bulk(eta) g_gb(eta) fchem_b(cB,cV) fchem_g(cB,cV)'
  #   function = 'fchem_b * g_bulk + fchem_g * g_gb'
  #   # derivative_order = 2
  #   outputs = 'exodus'
  # [../]

  # [./cVgraineq]   # can just define as MaterialConstant
  #   type = ParsedMaterial
  #   f_name = cVbeq
  #   material_property_names = 'T'
  #   constant_names        = 'kB           EfV'
  #   constant_expressions  = '8.6173324e-5 1.69'  # cVbeq = 2.2567e-11
  #   function = 'exp(-EfV/(kB*T))' # evaluate for T = 800
  # [../]
  # [./cVgbeq]   # can just define as MaterialConstant
  #   type = ParsedMaterial
  #   f_name = cVgeq
  #   material_property_names = 'T'
  #   constant_names        = 'kB           EfV'
  #   constant_expressions  = '8.6173324e-5 1.69'  # cVbeq = 2.2567e-11
  #   function = 'exp(-EfV/(kB*T))' # evaluate for T = 800
  # [../]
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
#   solve_type = PJFNK # NEWTON used in GrandPotentialPFM_Wg_GBads_tested.i
#   petsc_options_iname = '-pc_type -pc_asm_overlap -sub_pc_type'
#   petsc_options_value = 'asm      1               lu'
#
#   l_max_its = 20 # 15 #45
#   l_tol = 1e-5 # 1e-3
#   nl_max_its = 20 # 15
#   nl_rel_tol = 1e-8
#   nl_abs_tol = 1e-8
#
#   num_steps = 3000 # sbk mod
#   dt = 0.1 # 0.005
# []

[Executioner]
  type = Transient
  scheme = bdf2
  solve_type = PJFNK
  # solve_type = NEWTON # used in nonsplit.i
  petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart -pc_hypre_boomeramg_strong_threshold'
  petsc_options_value = 'hypre boomeramg 31 0.7'
  l_tol = 1.0e-4
  l_max_its = 30
  nl_max_its = 40
  nl_rel_tol = 1.0e-8
  start_time = 0.0
  num_steps = 1000
  [./TimeStepper]
    type = IterationAdaptiveDT
    dt = 0.01
    growth_factor = 1.2
    cutback_factor = 0.8
    optimal_iterations = 8
  [../]
  [./Adaptivity]
    initial_adaptivity = 1 # 2 is good for ldrd plot
    refine_fraction = 0.8
    coarsen_fraction = 0.05
    max_h_level = 1
  [../]
[]

# [Executioner]
#   type = Transient
#   solve_type = NEWTON
#   scheme = bdf2
#
#   # Alternative preconditioning using the additive Schwartz method and LU decomposition
#   #petsc_options_iname = '-pc_type -sub_ksp_type -sub_pc_type'
#   #petsc_options_value = 'asm      preonly       lu          '
#
#   # Preconditioning options using Hypre (algebraic multi-grid)
#   petsc_options_iname = '-pc_type -pc_hypre_type'
#   petsc_options_value = 'hypre    boomeramg'
#
#   l_max_its = 30
#   l_tol = 1e-4
#   nl_max_its = 20
#   nl_rel_tol = 1e-9
#
#   dt = 0.01
#   end_time = 20.0
# []


# [Postprocessors]
#   [./post_rhoB]
#     type = Element
#     ElementAverageMaterialProperty
#     # type = ElementIntegralMaterialProperty
#     mat_prop = rhoB
#     # execute_on = 'timestep_end'
#     outputs = 'exodus csv'
#   [../]
# []
#
# [VectorPostprocessors]
#   [./post_rhoB]
#     type =
#
# 	[./line_sample]
#     type = LineValueSampler
#     variable = 'rhoB eta'
#     start_point = '0 1 0'
#     end_point = '64 1 0'
#     num_points = 2000
#     sort_by = id
# 		# execute_on = 'timestep_end'
# 		outputs = csv
#   [../]
# []

[Outputs]
  execute_on = 'TIMESTEP_END'
  exodus = true
  csv = true
  checkpoint = true
[]
