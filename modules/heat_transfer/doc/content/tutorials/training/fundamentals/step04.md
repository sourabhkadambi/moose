# Step 4: Transient Heat Conduction

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- distinguish steady and transient heat equations;
- select initial and boundary conditions; and
- interpret time-step and transient-output controls.

## A note on this exercise's checks

The expected values in this exercise are MOOSE output for the reference
input, which uses MOOSE's default implicit (backward) Euler time integration.
A different `dt` gives a slightly different answer at the same time, which is
the subject of Substep 3.

## See MOOSE systems and objects used

| Input system | Object used here | Purpose in this exercise |
| - | - | - |
| [Mesh](syntax/Mesh/index.md) | [GeneratedMeshGenerator](source/meshgenerators/GeneratedMeshGenerator.md) | Create the rectangular finite-element mesh |
| [Variables](syntax/Variables/index.md) | Nonlinear variable `T`, with `initial_condition` | Define the unknown temperature field and its starting value |
| [Kernels](syntax/Kernels/index.md) | [HeatConduction](source/kernels/HeatConduction.md) | Add the heat-conduction term to the residual |
| [Kernels](syntax/Kernels/index.md) | [HeatConductionTimeDerivative](source/kernels/HeatConductionTimeDerivative.md) | Add the transient (time-derivative) term |
| [Materials](syntax/Materials/index.md) | [HeatConductionMaterial](source/materials/HeatConductionMaterial.md) | Provide thermal conductivity and specific heat |
| [Materials](syntax/Materials/index.md) | [GenericConstantMaterial](source/materials/GenericConstantMaterial.md) | Provide a constant density property |
| [BCs](syntax/BCs/index.md) | [DirichletBC](source/bcs/DirichletBC.md) | Prescribe both fixed boundary temperatures |
| [Executioner](syntax/Executioner/index.md) | [Transient](source/executioners/Transient.md) | Solve the time-dependent nonlinear system |
| [Outputs](syntax/Outputs/index.md) | [CSV](source/outputs/CSV.md) | Write postprocessor values for validation |

## Starting input

This is Step 1's exact steady baseline (both boundary temperatures,
material properties already in place), with one difference: a `density`
material property and a `specific_heat` parameter have already been added,
since a transient calculation needs both, and an `initial_condition` has
been set on `T`. The input is still configured as a `Steady` solve, though
— if you ran it as-is, you would just get Step 1's familiar steady answer.
The missing pieces are the time-derivative kernel itself and the switch to
a `Transient` executioner.

The `[Executioner]` block already sets `nl_abs_tol = 1e-8`. Keep that line.
As the bar approaches steady state, the residual falls to round-off level
before the default relative tolerance can be met. Without an absolute
tolerance, the long run in Substep 2 stops converging at about 5900 seconds.

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_start.i caption=Starting input file for Step 4.

## See parameters available for the required object

The missing kernel is `HeatConductionTimeDerivative`, in the `[Kernels]`
system, alongside the existing `HeatConduction` kernel. The object's
[complete reference page](source/kernels/HeatConductionTimeDerivative.md)
provides additional usage context.

!syntax parameters /Kernels/HeatConductionTimeDerivative heading='HeatConductionTimeDerivative parameters' heading-level=3

## An important detail about how each substep below works

Each substep below describes a SEPARATE, SHORT run that ends at a specific
`end_time` — not one long simulation you read multiple time points out of.
MOOSE's `CSV` output (with `execute_on = final`) only writes the state at
the end of whatever run you performed, so to compare two different times,
you run two different inputs, each with its own `end_time`.

## Guided exercise

!training sequence id=heat-transfer-step04 title='Step 4 progress' completion=heat-transfer-step04-complete next=step05.html next_label='Continue to Step 5'

!training! substep id=step04-substep-1 title='Add the transient terms' requires='heat-transfer-step04-substep01'

Add the `HeatConductionTimeDerivative` kernel and switch the `Executioner`
to `Transient`, with `dt = 100` and `end_time = 2000`. The bar starts
uniformly at 300 K and the right boundary is held at 400 K from the very
start of the simulation — predict, before running, whether the midpoint
temperature at `end_time = 2000` will be closer to 300 K (its initial
value) or 350 K (Step 1's steady-state midpoint for this same boundary
pair). Then run it and see which was closer.

!training check id=heat-transfer-step04-substep01 question='Enter the computed midpoint temperature, in K, at an end time of 2000 seconds.' answer=349.2314 tolerance=0.01 reveal=answer04.html

!training-end!

!training! substep id=step04-substep-2 title='Approach to steady state' requires='heat-transfer-step04-substep02'

Make a second copy with a much longer `end_time` (try `end_time = 20000`,
ten times longer than Substep 1), keeping the same `dt`. Compare its
midpoint temperature against Step 1's steady-state answer for these same
boundary values (350 K). The closer your `end_time` is to "long enough,"
the closer the two should agree.

!training check id=heat-transfer-step04-substep02 question='Enter the computed midpoint temperature, in K, at an end time of 20000 seconds.' answer=350.0 tolerance=0.01

!training-end!

!training! substep id=step04-substep-3 title='Time-step sensitivity' requires='heat-transfer-step04-substep03'

Keeping `end_time = 2000` from Substep 1, try a much larger `dt` (for
example, `dt = 1000`, so only two time steps occur) and a much smaller one
(for example, `dt = 10`). Compare the midpoint temperature across all three
`dt` choices. A result that barely changes as `dt` shrinks suggests your
original `dt` was already small enough to not meaningfully affect the
answer; a result that keeps changing suggests the opposite.

!training placeholder-check id=heat-transfer-step04-substep03 question='Compare the midpoint temperature across the three dt values, then enter the development unlock code to continue.'

!training-end!

!training! substep id=step04-substep-4 title='Full-profile check at a new time' requires='heat-transfer-step04-substep04'

Use `end_time = 1000` (a third, distinct time from Substeps 1 and 2) and
record the full five-point temperature profile at that time.

!training csv-check id=heat-transfer-step04-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_t1000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer04.html

!training-end!

!content pagination previous=tutorials/training/fundamentals/step03.md next=tutorials/training/fundamentals/step05.md
