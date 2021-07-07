# this input file test the implementation of the grand-potential phase-field model based on M.Plapp PRE 84,031601(2011)
# in this simple example, the liquid and solid free energies are parabola with the same curvature and the material properties are constant
# Note that this example also test The SusceptibilityTimeDerivative kernels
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
  [./wG]
  [../]
  [./eta]
  [../]
[]

[ICs]
  [./wG]
    type = ConstantIC
    variable = wG
    # note w = A*(c-cleq), A = 1.0, cleq = 0.0 ,i.e., w = c (in the matrix/liquid phase)
    value = 0
  [../]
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
[]

[Kernels]
  [./wG_dot]
    type = SusceptibilityTimeDerivative
    variable = wG
    f_name = chi
    args = '' # in this case chi (the susceptibility) is simply a constant
  [../]
  [./Diffusion]
    type = MatDiffusion
    variable = wG
    diffusivity = D
    args = ''
  [../]
  [./coupled_etadot]
    type = CoupledSusceptibilityTimeDerivative
    variable = wG
    v = eta
    f_name = ft
    args = 'eta'
  [../]
  [./AC_bulk]
    type = AllenCahn
    variable = eta
    f_name = F
    args = 'wG'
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
    prop_names  = 'kappa_op  D    L    chi  cbeq   cmeq   A'
    prop_values = '20       1.0  1.0  1.0  1.0  0.0  1.0'
  [../]

  [./matrix_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * wG^2/A - cmeq * wG'
    args = 'wG'
    f_name = fm
    material_property_names = 'cmeq A'
  [../]
  [./bubble_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * wG^2/A - cbeq * wG'
    args = 'wG'
    f_name = fb
    material_property_names = 'cbeq A'
  [../]
  [./switching_function]
    type = SwitchingFunctionMaterial
    eta = eta
    h_order = HIGH
  [../]
  [./barrier_function]
    type = BarrierFunctionMaterial
    eta = eta
  [../]
  [./cb]
    type = DerivativeParsedMaterial
    args = 'wG'
    f_name = cb
    material_property_names = 'A cbeq'
    function = 'wG/A + cbeq' # since w = A*(c-cseq)
    derivative_order = 2
  [../]
  [./cm]
    type = DerivativeParsedMaterial
    args = 'wG'
    f_name = cm
    material_property_names = 'A cmeq'
    function = 'wG/A + cmeq' # since w = A*(c-cleq)
    derivative_order = 2
  [../]
  [./total_GrandPotential]
    type = DerivativeTwoPhaseMaterial
    args = 'wG'
    eta = eta
    fa_name = fm
    fb_name = fb
    derivative_order = 2
    W = 16.0
  [../]
  [./coupled_eta_function]
    type = DerivativeParsedMaterial
    function = '(cb - cm) * dh'
    args = 'eta wG'
    f_name = ft
    material_property_names = 'cb cm dh:=D[h,eta]'
    derivative_order = 1
    outputs = exodus
  [../]

  [./concentration]
    type = ParsedMaterial
    f_name = c
    material_property_names = 'dF:=D[F,wG]'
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
#   scheme = bdfs
#   solve_type = NEWTON
#
#   l_max_its = 15
#   l_tol = 1e-3
#   nl_max_its = 15
#   nl_rel_tol = 1e-8
#   nl_abs_tol = 1e-8
#
#   num_steps = 10
#   dt = 0.1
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
