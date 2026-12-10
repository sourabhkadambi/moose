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

!training sequence id=heat-transfer-step02 title='Step 2 progress' completion=heat-transfer-step02-complete next=step03.html next_label='Continue to Step 3'

!training! substep id=step02-substep-1 title='Reproduce the baseline with a flux boundary condition' requires='heat-transfer-step02-substep01 heat-transfer-step02-substep01-flux'

Add a `NeumannBC` to the `right` boundary. For this kernel, the Neumann
`value` prescribes `k * dT/dx` at that boundary (the outward normal there
points in `+x`). Choose the value that reproduces Step 1's baseline profile
exactly — the same bar, the same 300 K/400 K endpoints, but with the right
end now driven by a flux instead of a fixed temperature.

Run your modified input and select the resulting CSV file.

!training csv-check id=heat-transfer-step02-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_solution_out.csv columns='T_x000 T_x025 T_x050 T_x075 T_x100' absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer02.html

Because there is no volumetric source anywhere in this bar, the heat flux
is the same constant value everywhere along its length — whatever flux
leaves through the right boundary must equal the flux leaving through the
left boundary. Enter the **magnitude** (always positive, regardless of
sign convention) of the `q_left` postprocessor from your CSV output.

!training check id=heat-transfer-step02-substep01-flux question='Enter the magnitude of q_left (in W/m^2) for this case.' answer=10000 tolerance=0.1

!training-end!

!training! substep id=step02-substep-2 title='Change the magnitude of the flux' requires='heat-transfer-step02-substep02-low heat-transfer-step02-substep02-high'

Keep the validated Substep 1 file, and make two more copies with different
`NeumannBC` values on the right boundary. Before each run, predict the
midpoint temperature using the same linear relationship you just used to
choose the Substep 1 flux value, then confirm it against your run.

| Run | Right-boundary flux value | Predicted midpoint | Computed midpoint |
| --- | --- | --- | --- |
| Lower flux | 5000 | | |
| Baseline (Substep 1) | 10000 | 350 | 350 |
| Higher flux | 15000 | | |

Enter the computed midpoint temperature when the flux value is 5000.

!training check id=heat-transfer-step02-substep02-low question='Enter the computed midpoint temperature when the right-boundary flux value is 5000.' answer=325 tolerance=0.01

Enter the computed midpoint temperature when the flux value is 15000.

!training check id=heat-transfer-step02-substep02-high question='Enter the computed midpoint temperature when the right-boundary flux value is 15000.' answer=375 tolerance=0.01

!training-end!

!training! substep id=step02-substep-3 title='The insulated limit' requires='heat-transfer-step02-substep03-midpoint heat-transfer-step02-substep03-right'

Set the right-boundary `NeumannBC` value to exactly 0 — an explicitly
insulated boundary. This is the same physical condition as the starting
input's missing boundary (no boundary condition specified is also zero
flux for this kernel), so you should see the same result either way.

With one end fixed at 300 K, no source anywhere in the bar, and zero flux
at the other end, nothing drives a temperature gradient. Predict the
temperature everywhere in the bar before you run this case.

Enter the computed midpoint temperature.

!training check id=heat-transfer-step02-substep03-midpoint question='Enter the computed midpoint temperature when the right-boundary flux value is 0.' answer=300 tolerance=0.01

Enter the computed temperature at the right boundary itself.

!training check id=heat-transfer-step02-substep03-right question='Enter the computed temperature at the right boundary when the flux value is 0.' answer=300 tolerance=0.01

!training-end!

!training! substep id=step02-substep-4 title='Full-profile validation' requires='heat-transfer-step02-substep04'

Set the right-boundary `NeumannBC` value to 8000 — a value not used in any
previous substep — and validate the complete five-point temperature
profile, not just the midpoint.

!training csv-check id=heat-transfer-step02-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step02/gold/step02_flux8000_out.csv columns='T_x000 T_x025 T_x050 T_x075 T_x100' absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer02.html

!training-end!

!content pagination previous=tutorials/training/fundamentals/step01.md next=tutorials/training/fundamentals/step03.md
