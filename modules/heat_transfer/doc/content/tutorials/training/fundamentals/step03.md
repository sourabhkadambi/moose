# Step 3: Volumetric Heat Generation

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- add a volumetric source term;
- locate and evaluate the peak temperature; and
- verify source and boundary heat balance.

## See MOOSE systems and objects used

| Input system | Object used here | Purpose in this exercise |
| - | - | - |
| [Mesh](syntax/Mesh/index.md) | [GeneratedMeshGenerator](source/meshgenerators/GeneratedMeshGenerator.md) | Create the rectangular finite-element mesh |
| [Variables](syntax/Variables/index.md) | Nonlinear variable `T` | Define the unknown temperature field |
| [Kernels](syntax/Kernels/index.md) | [HeatConduction](source/kernels/HeatConduction.md) | Add the heat-conduction term to the residual |
| [Kernels](syntax/Kernels/index.md) | [BodyForce](source/kernels/BodyForce.md) | Add a uniform volumetric heat source |
| [Materials](syntax/Materials/index.md) | [HeatConductionMaterial](source/materials/HeatConductionMaterial.md) | Provide thermal conductivity |
| [BCs](syntax/BCs/index.md) | [DirichletBC](source/bcs/DirichletBC.md) | Prescribe both fixed boundary temperatures |
| [Postprocessors](syntax/Postprocessors/index.md) | [PointValue](source/postprocessors/PointValue.md) | Sample temperature at specified points |
| [Postprocessors](syntax/Postprocessors/index.md) | [SideDiffusiveFluxAverage](source/postprocessors/SideDiffusiveFluxAverage.md) | Measure the computed heat flux at a boundary |
| [Executioner](syntax/Executioner/index.md) | [Steady](source/executioners/Steady.md) | Solve the steady nonlinear system |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |

## Starting input

This exercise uses the same bar, mesh, material, and `HeatConduction`
kernel as Steps 1 and 2, but now with BOTH ends held at the same fixed
temperature (300 K) — symmetric boundary conditions. With no source term,
this would simply produce a uniform 300 K bar, which is not very
interesting. The missing piece is a volumetric heat source somewhere
inside the bar itself, not at either boundary.

The same `q_left` heat-flux postprocessor from Step 2 has already been
added, which you will use again here for an energy-balance check.

!listing modules/heat_transfer/tutorials/training/fundamentals/step03/step03_start.i caption=Starting input file for Step 3.

## See parameters available for the required object

The missing object is a `BodyForce` kernel in the `[Kernels]` system — a
general-purpose MOOSE kernel that adds a prescribed source term to a
field's governing equation. The object's
[complete reference page](source/kernels/BodyForce.md) provides additional
usage context.

!syntax parameters /Kernels/BodyForce heading='BodyForce parameters' heading-level=3

## A sanity check worth knowing before you run anything

Adding heat to the interior of a bar whose ends are both held at a fixed
temperature should raise the temperature somewhere in between — the
midpoint should end up ABOVE 300 K, not below it. If your result instead
shows a dip below 300 K at the midpoint, the sign of your `BodyForce`
`value` is very likely backward for the convention this exercise assumes;
try negating it rather than assuming the rest of the derivation is wrong.

## Guided exercise

!training sequence id=heat-transfer-step03 title='Step 3 progress' completion=heat-transfer-step03-complete next=step04.html next_label='Continue to Step 4'

!training! substep id=step03-substep-1 title='Add the volumetric source' requires='heat-transfer-step03-substep01 heat-transfer-step03-substep01-flux'

Add a `BodyForce` kernel to reproduce a peak (midpoint) temperature of
400 K, with both boundaries held at 300 K as given. By symmetry, the
peak occurs exactly at the midpoint of the bar.

Run your modified input and select the resulting CSV file.

!training csv-check id=heat-transfer-step03-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_solution_out.csv columns='T_x000 T_x025 T_x050 T_x075 T_x100' absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer03.html

By symmetry, exactly half of the total heat generated in the bar leaves
through each boundary, so the exact wall flux is `Q*L/2`, which is 40000 W/m^2
here. The `q_left` postprocessor does not report exactly that value.
`SideDiffusiveFluxAverage` evaluates the temperature gradient inside the
element next to the boundary, and with linear elements that gradient belongs
to the middle of the element rather than to the wall. On this mesh (`nx` 20)
MOOSE reports 38000. Doubling `nx` halves the difference: 39000 with `nx` 40
and 39500 with `nx` 80. The sampled temperatures are not affected.

Enter the magnitude of `q_left` that your run reports.

!training check id=heat-transfer-step03-substep01-flux question='Enter the magnitude of q_left (in W/m^2) that MOOSE reports for this case.' answer=38000 tolerance=1

!training-end!

!training! substep id=step03-substep-2 title='Change the source strength' requires='heat-transfer-step03-substep02-low heat-transfer-step03-substep02-high'

Keep both boundaries fixed at 300 K, and make two more copies of your input
with different `BodyForce` values. Predict the peak temperature using the
same relationship you used to choose the Substep 1 source strength, then
confirm it against your run.

Enter the computed peak temperature for a source of 400000.

!training check id=heat-transfer-step03-substep02-low question='Enter the computed peak temperature when the volumetric source is 400000.' answer=350 tolerance=0.01

Enter the computed peak temperature for a source of 1200000.

!training check id=heat-transfer-step03-substep02-high question='Enter the computed peak temperature when the volumetric source is 1200000.' answer=450 tolerance=0.01

!training-end!

!training! substep id=step03-substep-3 title='Heat balance at a different source strength' requires='heat-transfer-step03-substep03'

Using your Substep 2 "high" case (source value 1200000), predict the exact
wall flux with the same reasoning as Substep 1, and predict what `q_left`
will report on this mesh. Then enter the magnitude of `q_left` from that run.

!training check id=heat-transfer-step03-substep03 question='Enter the magnitude of q_left (in W/m^2) that MOOSE reports when the volumetric source is 1200000.' answer=57000 tolerance=1

!training-end!

!training! substep id=step03-substep-4 title='Full-profile validation' requires='heat-transfer-step03-substep04'

Set the volumetric source to 1600000 — a value not used in any previous
substep — and validate the complete five-point temperature profile.

!training csv-check id=heat-transfer-step03-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_q1600000_out.csv columns='T_x000 T_x025 T_x050 T_x075 T_x100' absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer03.html

!training-end!

!content pagination previous=tutorials/training/fundamentals/step02.md next=tutorials/training/fundamentals/step04.md
