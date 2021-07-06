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
[]

[AuxVariables]
  [./ftotal]
    order = CONSTANT
    family = MONOMIAL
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
[]

[AuxKernels]
  [./TotalFreeEnergy]
    variable = ftotal
    type = KKSGlobalFreeEnergy
    fa_name = fm
    fb_name = fb
    h_name = hb
    g_name = g_norm
    w = 1.0
  [../]
[]

[Materials]
  [./constants]
    type = GenericConstantMaterial
  # prop desc =  'grad_coeff mob  barrier_ht  eigen_strain  GB_eq_conc GB_pressure GB_bulk_mod  GB_poisson'
    prop_names = 'kappa L M  W  cGbeq  cGmeq  km  kb'
    prop_values = '20   1  1 1    1       0  1   1'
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
[]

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
