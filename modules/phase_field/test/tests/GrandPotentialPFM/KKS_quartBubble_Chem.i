[Mesh]
  type = GeneratedMesh
  dim = 2
  nx = 16
  ny = 16
  xmax = 32
  xmin = 0
  ymax = 32
  ymin = 0
  uniform_refine = 2
  # elem_type = QUAD4
  # uniform_refine = 2
[]

# [GlobalParams]
#   radius = 20
#   int_width = 4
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
  [./aux_ftotal]
    order = CONSTANT
    family = MONOMIAL
  [../]
[]

[ICs]
  [./eta]
    type = SmoothCircleIC # MultiSmoothCircleIC
    variable = eta
    invalue = 1
    outvalue = 0
    radius = 20
    int_width = 4
    x1 = 0
    y1 = 0
  [../]
  [./cG]
    type = SmoothCircleIC # MultiSmoothCircleIC
    variable = cG
    invalue = 0.6
    outvalue = 0.01
    radius = 20
    int_width = 4
    x1 = 0
    y1 = 0
  [../]
  [./cGm]
    type = ConstantIC
    variable = cGm
    value = 0.01
  [../]
  [./cGb]
    type = ConstantIC
    variable = cGb
    value = 0.6
  [../]
  # [./wG]
  #   type = ConstantIC
  #   variable = wG
  #   value = 0
  # [../]
[]

[BCs]
  [./Periodic]
    [./All] # normal and AEH disp
      # variable = 'eta wG cG cGm cGb'
      auto_direction = 'x y'
    [../]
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
    ca = cGb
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
  [../]
[]

[AuxKernels]
  # [./aux_ftotal]
  #   type = KKSMultiFreeEnergy
  #   Fj_names = 'fm fb'
  #   hj_names = 'hm hb'
  #   gj_names = 'g_norm g_norm'
  #   variable = aux_ftotal
  #   w = 0.1 # 0.1
  #   interfacial_vars =  'eta'
  #   kappa_names =       'kappa'
  # [../]
  [./GlobalFreeEnergy]
    variable = aux_ftotal
    type = KKSGlobalFreeEnergy # Check what g function is used!!! w = 16*0.4
    fa_name = fm
    fb_name = fb
    h_name = hb
    g_name = g_norm
    w = 1
  [../]
[]

[Materials]
  [./constants]
    type = GenericConstantMaterial
  # prop desc =  'grad_coeff mob  barrier_ht  eigen_strain  GB_eq_conc GB_pressure GB_bulk_mod  GB_poisson'
    prop_names = 'kappa L M  W  cGbeq  cGmeq  km  kb'
    prop_values = '1   1  1 1  0.6    0.01  1   1'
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


# [Executioner]
#   type = Transient
#   solve_type = 'PJFNK'
#
#   petsc_options_iname = '-pctype -sub_pc_type -sub_pc_factor_shift_type -pc_factor_shift_type'
#   petsc_options_value = ' asm    lu          nonzero                    nonzero'
#
#   l_max_its = 100
#   nl_max_its = 100
#   num_steps = 100
#
#   dt = 0.1
# []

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
#     dt = 0.1
#     growth_factor = 1.2
#     cutback_factor = 0.8
#     optimal_iterations = 8
#   [../]
#   [./Adaptivity]
#     initial_adaptivity = 2
#     refine_fraction = 0.8
#     coarsen_fraction = 0.05
#     max_h_level = 4
#   [../]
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
  execute_on = 'TIMESTEP_END'
  exodus = true
  # csv = true
  checkpoint = true
[]
