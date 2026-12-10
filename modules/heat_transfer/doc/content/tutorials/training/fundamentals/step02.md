# Step 2: Prescribed Heat Flux and Energy Balance

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- apply a flux boundary condition;
- distinguish boundary flux from boundary temperature; and
- compare an imposed boundary flux against the flux MOOSE actually computes,
  as a direct check of energy balance.

## See MOOSE systems and objects used

The links below open the existing MOOSE reference documentation. A *system*
organizes a part of the input file; an *object* supplies a particular behavior
inside that system.

| Input system | Object used here | Purpose in this exercise |
| - | - | - |
| [Mesh](syntax/Mesh/index.md) | [GeneratedMeshGenerator](source/meshgenerators/GeneratedMeshGenerator.md) | Create the rectangular finite-element mesh |
| [Variables](syntax/Variables/index.md) | Nonlinear variable `T` | Define the unknown temperature field |
| [Kernels](syntax/Kernels/index.md) | [HeatConduction](source/kernels/HeatConduction.md) | Add the heat-conduction term to the residual |
| [Materials](syntax/Materials/index.md) | [HeatConductionMaterial](source/materials/HeatConductionMaterial.md) | Provide thermal conductivity |
| [BCs](syntax/BCs/index.md) | [DirichletBC](source/bcs/DirichletBC.md) | Prescribe the fixed left-boundary temperature |
| [BCs](syntax/BCs/index.md) | [NeumannBC](source/bcs/NeumannBC.md) | Prescribe the right-boundary heat flux |
| [Postprocessors](syntax/Postprocessors/index.md) | [PointValue](source/postprocessors/PointValue.md) | Sample temperature at specified points |
| [Postprocessors](syntax/Postprocessors/index.md) | [SideDiffusiveFluxAverage](source/postprocessors/SideDiffusiveFluxAverage.md) | Measure the actual computed heat flux at a boundary |
| [Executioner](syntax/Executioner/index.md) | [Steady](source/executioners/Steady.md) | Solve the steady nonlinear system |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |

## Starting input

This exercise reuses Step 1's bar: the same mesh, material, and `HeatConduction`
kernel, with the left boundary still held at 300 K. The right boundary,
however, has no boundary condition at all yet. A boundary with nothing
specified is a *natural* boundary condition for this kernel, and for this
physics, "nothing specified" means zero flux (insulated) — you will see this
directly in Substep 3.

A heat-flux postprocessor (`q_left`, using `SideDiffusiveFluxAverage`) has
already been added at the left boundary, alongside the five temperature
postprocessors from Step 1.

!listing modules/heat_transfer/tutorials/training/fundamentals/step02/step02_start.i caption=Starting input file for Step 2.

## See parameters available for the required object

The missing object is a `NeumannBC` in the `[BCs]` system. The parameter
groups below are generated from the application executable, so they stay in
sync with the installed MOOSE version. Expand a group to inspect its available
input options. The object's [complete reference page](source/bcs/NeumannBC.md)
provides additional usage context.

!syntax parameters /BCs/NeumannBC heading='NeumannBC parameters' heading-level=3

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step02 title='Step 2 progress' completion=heat-transfer-step02-complete next=step03.html next_label='Continue to Step 3'

!training! substep id=step02-substep-1 title='Reproduce the baseline with a flux boundary condition' requires='heat-transfer-step02-substep01'

Add a `NeumannBC` to the `right` boundary. For this kernel, the Neumann
`value` prescribes `k * dT/dx` at that boundary (the outward normal there
points in `+x`). Choose the value that reproduces Step 1's baseline profile
exactly: the same bar, the same 300 K and 400 K endpoints, but with the right
end now driven by a flux instead of a fixed temperature.

Because there is no volumetric source anywhere in this bar, the heat flux is
the same everywhere along its length. The heat that enters through the right
boundary leaves through the left boundary, where the `q_left` postprocessor
reports it.

Run your modified input and upload the resulting CSV file.

!style! class=moose-training-hint

#### Physics

With no source the temperature gradient is constant, as in Step 1. Work out
the gradient that takes the bar from 300 K to 400 K over its length, and
multiply it by the conductivity.

#### MOOSE system

A prescribed flux is a `NeumannBC` in the `[BCs]` block. It needs the
variable, the boundary and the value.

!style-end!

!training csv-check id=heat-transfer-step02-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step02/step02_solution.i caption=Reference Step 2 solution (reproduces the Step 1 baseline).

The value is `k * (T(L) - T(0)) / L`, which is 10 times 100 divided by 0.1,
or 10000. The profile is 300, 325, 350, 375, 400, and `q_left` reports 10000.

In Step 1, with the same conductivity of 10, `q_x` is -10000, and the `NeumannBC` value here is
10000, with the opposite sign. They describe the same heat flow. `q_x` is the flux in the `+x`
direction. The `NeumannBC` value is the heat entering the bar through the
boundary where it is applied, and `q_left` is the heat leaving through the
left boundary.

!style-end!

!training-end!

!training! substep id=step02-substep-2 title='Change the magnitude of the flux' requires='heat-transfer-step02-substep02'

Keep the validated Substep 1 file, and make two more copies with `NeumannBC`
values of 5000 and 15000 on the right boundary. Before each run, predict the
midpoint temperature using the same linear relationship you used to choose the
Substep 1 value, then confirm it against your run.

| Run | Right-boundary flux value | Predicted midpoint | Computed midpoint |
| --- | --- | --- | --- |
| Lower flux | 5000 | | |
| Baseline (Substep 1) | 10000 | 350 | 350 |
| Higher flux | 15000 | | |

Upload the CSV file of the case with a flux value of 15000.

!style! class=moose-training-hint

The gradient is the flux value divided by the conductivity. The midpoint is
half the bar length away from the end that is fixed at 300 K.

!style-end!

!training csv-check id=heat-transfer-step02-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_flux15000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Right-boundary flux value | Midpoint temperature | Right-boundary temperature | `q_left` |
| -: | -: | -: | -: |
| 5000 | 325 | 350 | 5000 |
| 10000 (baseline) | 350 | 400 | 10000 |
| 15000 | 375 | 450 | 15000 |

The heat leaving through the left boundary equals the heat entering through
the right boundary in every case, which is steady-state energy conservation.

!style-end!

!training-end!

!training! substep id=step02-substep-3 title='The insulated limit' requires='heat-transfer-step02-substep03'

Set the right-boundary `NeumannBC` value to exactly 0, an explicitly
insulated boundary. This is the same physical condition as the starting
input's missing boundary: for this kernel, a boundary with no boundary
condition also has zero flux.

With one end fixed at 300 K, no source anywhere in the bar, and zero flux
at the other end, predict the temperature everywhere in the bar before you
run this case.

Upload the CSV file of this run.

!style! class=moose-training-hint

Nothing in this case drives a temperature gradient. Ask what the profile must
look like if no heat enters or leaves at the right end.

!style-end!

!training csv-check id=heat-transfer-step02-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_flux0_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

Every sampled temperature is 300, and `q_left` is zero. MOOSE prints a
`q_left` of about one millionth, which is round-off in the solve. Running the
starting input with no right boundary condition gives the same result.

!style-end!

!training-end!

!training! substep id=step02-substep-4 title='Full-profile validation' requires='heat-transfer-step02-substep04'

Set the right-boundary `NeumannBC` value to 8000, a value not used in any
previous substep, and validate the complete five-point temperature profile
and the heat flux.

Upload the CSV file of this run.

!style! class=moose-training-hint

Use the same relationship as before: the gradient is the flux value divided
by the conductivity.

!style-end!

!training csv-check id=heat-transfer-step02-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_flux8000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The gradient is 800 per unit length, so the profile is 300, 320, 340, 360,
380, and `q_left` reports 8000.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step01.md next=tutorials/training/fundamentals/step03.md
