[Mesh]
  [bar]
    type = GeneratedMeshGenerator
    dim = 2
    nx = 20
    ny = 4
    xmax = 0.1
    ymax = 0.02
  []
[]

[Variables]
  [T]
  []
[]

[Functions]
  [source_fn]
    type = ParsedFunction
    expression = '986960.4401 * sin(pi*x/0.1)'
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [source]
    type = BodyForce
    variable = T
    function = source_fn
  []
[]

[Materials]
  [thermal]
    type = HeatConductionMaterial
    thermal_conductivity = 10
  []
[]

[BCs]
  [left]
    type = DirichletBC
    variable = T
    boundary = left
    value = 300
  []
  [right]
    type = DirichletBC
    variable = T
    boundary = right
    value = 300
  []
[]

[Postprocessors]
  [flux_left]
    type = SideDiffusiveFluxIntegral
    variable = T
    boundary = left
    diffusivity = thermal_conductivity
  []
  [flux_right]
    type = SideDiffusiveFluxIntegral
    variable = T
    boundary = right
    diffusivity = thermal_conductivity
  []
[]

[Executioner]
  type = Steady
[]

[Outputs]
  exodus = true

  [csv]
    type = CSV
    execute_on = final
    append_object_name = false
  []
[]
