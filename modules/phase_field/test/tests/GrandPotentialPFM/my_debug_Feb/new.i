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
  [./wG]
  [../]
  [./eta]
  [../]
[]

[ICs]
  [./wG]
    type = SmoothCircleIC
    variable = wG
    # note w = A*(c-cleq), A = 1.0, cleq = 0.0 ,i.e., w = c (in the matrix/liquid phase)
    outvalue = 0
    invalue = 0
  [../]
  [./eta]
    type = SmoothCircleIC
    variable = eta
    outvalue = 0
    invalue = 1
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
    args = 'eta' # wG'
  [../]
  [./AC_bulk]
    type = AllenCahn
    variable = eta
    f_name = omegatotal
    args = 'wG' # eta'
    mob_name = L
  [../]
  [./AC_int]
    type = ACInterface
    variable = eta
    kappa_name = kappa
    mob_name = L
  [../]
  [./e_dot]
    type = TimeDerivative
    variable = eta
  [../]
[]

[Materials]
  [./constants]
    type = GenericConstantMaterial
    prop_names  = 'kappa     D    L    chi  cGmeq  cGbeq   kb   kg  W'
    prop_values = '1         1    1     1    0.1     0.9       1   1   1'
  [../]

  [./matrix_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * wG^2/km - cGmeq * wG'
    args = 'wG'
    f_name = omegam
    material_property_names = 'cGmeq km'
  [../]
  [./bubble_GrandPotential]
    type = DerivativeParsedMaterial
    function = '-0.5 * wG^2/kb - cGbeq * wG'
    args = 'wG'
    f_name = omegab
    material_property_names = 'cGbeq kb'
  [../]
  [./switching_function]
    type = SwitchingFunctionMaterial
    eta = eta
    h_order = HIGH
    function_name = h
  [../]
  [./barrier_function]
    type = BarrierFunctionMaterial
    eta = eta
    # function_name = g_moose
  [../]
  # [./g_norm]
  #   type = DerivativeParsedMaterial
  #   f_name = g_norm
  #   function = '16.0*g_moose'
  #   material_property_names = 'g_moose'
  #   args = 'eta'
  #   derivative_order = 2
  #   outputs = exodus
  # [../]
  [./cGm]
    type = DerivativeParsedMaterial
    args = 'wG'
    f_name = cGm
    material_property_names = 'km cGmeq'
    function = 'wG/km + cGmeq' # since w = km*(cGm-cGmeq)
    derivative_order = 2
    outputs = exodus
  [../]
  [./cGb]
    type = DerivativeParsedMaterial
    args = 'wG'
    f_name = cGb
    material_property_names = 'kb cGbeq'
    function = 'wG/kb + cGbeq' # since wG = kb*(cGb-cGbeq)
    derivative_order = 2
    outputs = exodus
  [../]
  # [./total_GrandPotential]
  #   type = DerivativeParsedMaterial
  #   f_name = omegatotal
  #   function = 'omegam*(1-h) + omegab*h + W*g_norm'
  #   material_property_names = 'omegam(wG) omegab(wG) h(eta) g_norm(eta) W'
  #   args = 'wG eta'
  #   derivative_order = 2
  #   outputs = exodus
  # [../]
  [./total_GrandPotential]
    type = DerivativeTwoPhaseMaterial
    args = 'wG'
    eta = eta
    f_name = omegatotal
    fa_name = omegam
    fb_name = omegab
    # g = g_moose
    # h = h
    derivative_order = 2
    W = 1.0
  [../]
  [./coupled_eta_function]
    type = DerivativeParsedMaterial
    function = '(cGb - cGm) * dh'
    args = 'eta wG'
    f_name = ft
    material_property_names = 'cGb cGm dh:=D[h,eta]'
    derivative_order = 2
    outputs = exodus
  [../]

  [./concentration]
    type = ParsedMaterial
    f_name = cG
    material_property_names = 'domegatotal:=D[omegatotal,wG]'
    function = '-domegatotal'
    outputs = exodus
  [../]
[]

# [Postprocessors]
#   [./C]
#     type = ElementIntegralMaterialProperty
#     mat_prop = c
#     execute_on = 'initial timestep_end'
#   [../]
# []

[Preconditioning]
  [./SMP]
    type = SMP
    full = true
  [../]
[]

[Executioner]
  type = Transient
  scheme = bdf2
  solve_type = NEWTON

  l_max_its = 15
  l_tol = 1e-3
  nl_max_its = 15
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-8

  num_steps = 5
  dt = 0.1
[]

[Outputs]
  exodus = true
  csv = true
  # execute_on = 'TIMESTEP_END'
[]
