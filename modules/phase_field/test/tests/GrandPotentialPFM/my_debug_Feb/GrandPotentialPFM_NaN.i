# this input file test the implementation of the grand-potential phase-field model based on M.Plapp PRE 84,031601(2011)
# in this simple example, the liquid and solid free energies are parabola with the same curvature and the material properties are constant
# Note that this example also test The SusceptibilityTimeDerivative kernels
[Mesh]
  type = GeneratedMesh
  dim = 2
  nx = 16
  ny = 16
  xmax = 32
  ymax = 32
[]

[GlobalParams]
  radius = 20.0
  int_width = 4.0
  x1 = 0
  y1 = 0
[]

[Variables]
  [./w]
  [../]
  [./eta]
  [../]
[]

[ICs]
  [./w]
    type = SmoothCircleIC
    variable = w
    # note w = A*(c-cleq), A = 1.0, cleq = 0.0 ,i.e., w = c (in the matrix/liquid phase)
    outvalue = 0
    invalue = 0
  [../]
  [./eta]
    type = SmoothCircleIC
    variable = eta
    outvalue = 0.0
    invalue = 1.0
  [../]
[]

[Kernels]
  [./w_dot]
    type = SusceptibilityTimeDerivative
    variable = w
    f_name = chi
    args = '' # in this case chi (the susceptibility) is simply a constant
  [../]
  [./Diffusion]
    type = MatDiffusion
    variable = w
    diffusivity = D
    args = ''
  [../]
  [./coupled_etadot]
    type = CoupledSusceptibilityTimeDerivative
    variable = w
    v = eta
    f_name = ft
    args = 'eta'
  [../]
  [./AC_bulk]
    type = AllenCahn
    variable = eta
    f_name = F
    args = 'w'
  [../]
  [./AC_int]
    type = ACInterface
    variable = eta
  [../]
  [./e_dot]
    type = TimeDerivative
    variable = eta
  [../]
[]

[Materials]
  [./constants]
    type = GenericConstantMaterial
    prop_names  = 'kappa_op  D    L    chi  cseq   cleq   k  W'
    prop_values = '4.0      1.0  1.0  1.0   0.01    0.99  1.0  1.0'
  [../]

  [./liquid_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * w^2/k - cleq * w'
    args = 'w'
    f_name = f1
    material_property_names = 'cleq k'
  [../]
  [./solid_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * w^2/k - cseq * w'
    args = 'w'
    f_name = f2
    material_property_names = 'cseq k'
  [../]
  [./switching_function]
    type = SwitchingFunctionMaterial
    eta = eta
    h_order = HIGH
  [../]
  [./barrier_function]
    type = BarrierFunctionMaterial
    eta = eta
    function_name = g
  [../]
  [./g_norm]
    type = DerivativeParsedMaterial
    f_name = g_norm
    function = '16*g'
    material_property_names = 'g(eta)'
    args = 'eta'
    derivative_order = 2
    outputs = exodus
  [../]
  [./cs]
    type = DerivativeParsedMaterial
    args = 'w'
    f_name = cs
    material_property_names = 'A cseq'
    function = 'w/A + cseq' # since w = A*(c-cseq)
    derivative_order = 2
  [../]
  [./cl]
    type = DerivativeParsedMaterial
    args = 'w'
    f_name = cl
    material_property_names = 'A cleq'
    function = 'w/A + cleq' # since w = A*(c-cleq)
    derivative_order = 2
  [../]
  [./total_GrandPotential]
    type = DerivativeTwoPhaseMaterial
    args = 'w'
    eta = eta
    fa_name = f1
    fb_name = f2
    # g = g_norm
    # h = h
    derivative_order = 2
    W = 1.0
  [../]
  # [./total_GrandPotential]
  #   type = DerivativeParsedMaterial
  #   f_name = F
  #   function = 'f1*(1.0-h) + f2*h + g_norm'
  #   material_property_names = 'f1(w) f2(w) h(eta) g_norm(eta)'
  #   args = 'w eta'
  #   derivative_order = 2
  #   outputs = exodus
  # [../]
  [./coupled_eta_function]
    type = DerivativeParsedMaterial
    function = '(cs - cl) * dh'
    args = 'eta w'
    f_name = ft
    material_property_names = 'cs cl dh:=D[h,eta]'
    derivative_order = 2
    outputs = exodus
  [../]

  [./concentration]
    type = ParsedMaterial
    f_name = c
    material_property_names = 'dF:=D[F,w]'
    function = '-dF'
    outputs = exodus
  [../]
[]

[Postprocessors]
  [./C]
    type = ElementIntegralMaterialProperty
    mat_prop = c
    execute_on = 'initial timestep_end'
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
    [./GJI_eta]
     type = GradientJumpIndicator
     variable = eta
    [../]
  [../]
  [./Markers]
    [./EFM_eta]
      type = ErrorFractionMarker
      coarsen = 0.05
      refine = 0.5
      indicator = GJI_eta
    [../]
    [./combo]
      type = ComboMarker
      markers = 'EFM_eta'
    [../]
  [../]
[]

[Outputs]
  # execute_on = 'TIMESTEP_END'
  exodus = true
  csv = true
  checkpoint = true
[]
