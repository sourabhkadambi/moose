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

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step03 title='Step 3 progress' completion=heat-transfer-step03-complete next=step04.html next_label='Continue to Step 4'

!training! substep id=step03-substep-1 title='Add the volumetric source' requires='heat-transfer-step03-substep01'

Add a `BodyForce` kernel to reproduce a peak (midpoint) temperature of
400 K, with both boundaries held at 300 K as given. By symmetry, the
peak occurs exactly at the midpoint of the bar.

By symmetry, exactly half of the total heat generated in the bar leaves
through each boundary, so the exact wall flux is `Q*L/2`. The `q_left`
postprocessor does not report exactly that value. `SideDiffusiveFluxAverage`
evaluates the temperature gradient inside the element next to the boundary,
and with linear elements that gradient belongs to the middle of the element
rather than to the wall. Compare the two when you have your result.

Run your modified input and upload the resulting CSV file.

!style! class=moose-training-hint

#### Physics

With a uniform source `Q` and both ends held at `T0`, the steady solution is
the parabola `T(x) = T0 + Q/(2k) * x * (L - x)`. Its peak, at the midpoint, is
`T0 + Q*L^2/(8k)`. Solve that for the source that gives a peak of 400 K.

#### MOOSE system

A volumetric source is a `BodyForce` kernel in the `[Kernels]` block, beside
the existing `HeatConduction` kernel. It needs the variable and the source
`value`. A positive value adds heat.

!style-end!

!training csv-check id=heat-transfer-step03-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step03/step03_solution.i caption=Reference Step 3 solution.

The source is `8k * (T_peak - T0) / L^2`, which is 80 times 100 divided by
0.01, or 800000. The profile is 300, 375, 400, 375, 300.

The exact wall flux is `Q*L/2`, or 40000. On this mesh (`nx` 20) `q_left`
reports 38000, which is `Q*(L - h)/2` with `h` the element length. Doubling
`nx` halves the difference: 39000 with `nx` 40 and 39500 with `nx` 80. The
sampled temperatures are exact at the nodes on every mesh.

!style-end!

!training-end!

!training! substep id=step03-substep-2 title='Change the source strength' requires='heat-transfer-step03-substep02'

Keep both boundaries fixed at 300 K, and make two more copies of your input
with `BodyForce` values of 400000 and 1200000. Predict the peak temperature
using the same relationship you used to choose the Substep 1 source strength,
then confirm it against your runs.

Upload the CSV file of the case with a source of 400000.

!style! class=moose-training-hint

The temperature rise above 300 K is proportional to the source strength.

!style-end!

!training csv-check id=heat-transfer-step03-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_q400000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Volumetric source | Peak temperature | Exact wall flux `Q*L/2` | `q_left` reported with `nx` 20 |
| -: | -: | -: | -: |
| 400000 | 350 | 20000 | 19000 |
| 800000 (baseline) | 400 | 40000 | 38000 |
| 1200000 | 450 | 60000 | 57000 |

Doubling the source doubles the temperature rise above the boundary value,
not the peak temperature itself.

!style-end!

!training-end!

!training! substep id=step03-substep-3 title='Heat balance at a different source strength' requires='heat-transfer-step03-substep03'

Using your case with a source of 1200000, predict the exact wall flux with
the same reasoning as Substep 1, and predict what `q_left` will report on
this mesh.

Upload the CSV file of that run.

!style! class=moose-training-hint

The exact wall flux is `Q*L/2`. `q_left` uses the gradient half an element
away from the wall, so it reports `Q*(L - h)/2`, where `h` is the element
length, 0.005 on this mesh.

!style-end!

!training csv-check id=heat-transfer-step03-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_q1200000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The exact wall flux is 60000. `q_left` reports 57000 on this mesh. The peak
temperature is 450.

!style-end!

!training-end!

!training! substep id=step03-substep-4 title='Full-profile validation' requires='heat-transfer-step03-substep04'

Set the volumetric source to 1600000, a value not used in any previous
substep, and validate the complete five-point temperature profile.

Upload the CSV file of this run.

!style! class=moose-training-hint

This is twice the baseline source, so every temperature rise above 300 K is
twice the baseline rise.

!style-end!

!training csv-check id=heat-transfer-step03-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step03/gold/step03_q1600000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 300, 450, 500, 450, 300. The exact wall flux is 80000, and
`q_left` reports 76000 on this mesh.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step02.md next=tutorials/training/fundamentals/step04.md
