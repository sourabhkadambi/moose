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

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step04 title='Step 4 progress' completion=heat-transfer-step04-complete next=step05.html next_label='Continue to Step 5'

!training! substep id=step04-substep-1 title='Add the transient terms' requires='heat-transfer-step04-substep01'

Add the `HeatConductionTimeDerivative` kernel and switch the `Executioner`
to `Transient`, with `dt = 100` and `end_time = 2000`. Keep the `nl_abs_tol`
line. The bar starts uniformly at 300 K and the right boundary is held at
400 K from the very start of the simulation. Before running, predict whether
the midpoint temperature at `end_time = 2000` will be closer to 300 K (its
initial value) or 350 K (Step 1's steady-state midpoint for this same
boundary pair).

Run your modified input and upload the resulting CSV file.

!style! class=moose-training-hint

#### Physics

A transient problem adds the term `rho * c_p * dT/dt` to the conduction
equation. The bar starts at its initial temperature and moves toward the
steady profile Step 1 found for the same boundary values.

#### MOOSE system

The time-derivative term is a `HeatConductionTimeDerivative` kernel in the
`[Kernels]` block, beside `HeatConduction`. It needs the variable and the
names of the density and specific-heat properties, which the starting input
already provides. The `[Executioner]` type changes from `Steady` to
`Transient`, with a `dt` and an `end_time`.

!style-end!

!training csv-check id=heat-transfer-step04-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_solution.i caption=Reference Step 4 solution, end time 2000.

The midpoint is 349.2314 K at `end_time = 2000`, already close to the
steady-state value of 350 K. The full profile is 300, 324.4565, 349.2314,
374.4565, 400.

!style-end!

!training-end!

!training! substep id=step04-substep-2 title='Approach to steady state' requires='heat-transfer-step04-substep02'

Make a second copy with a much longer `end_time` of 20000, ten times longer
than Substep 1, keeping the same `dt`. Compare its profile against Step 1's
steady-state answer for these same boundary values.

Upload the CSV file of this run.

!style! class=moose-training-hint

The longer the run, the closer the bar comes to Step 1's steady profile.
Predict the five temperatures before you look at the CSV file.

!style-end!

!training csv-check id=heat-transfer-step04-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_t20000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 300, 325, 350, 375, 400, the steady state of Step 1.

This long run relies on the `nl_abs_tol = 1e-8` line in the `[Executioner]`
block. Near steady state the residual reaches round-off level, the default
relative tolerance can no longer be met, and without an absolute tolerance
MOOSE cuts the time step repeatedly and stops at about 5900 seconds.

!style-end!

!training-end!

!training! substep id=step04-substep-3 title='Time-step sensitivity' requires='heat-transfer-step04-substep03'

Keeping `end_time = 2000` from Substep 1, try a much larger `dt` of 1000, so
that only two time steps occur, and a much smaller one of 10. Compare the
midpoint temperature across all three `dt` choices. A result that barely
changes as `dt` shrinks suggests that the time step is small enough. A result
that keeps changing suggests the opposite.

Upload the CSV file of the run with `dt = 1000`.

!style! class=moose-training-hint

MOOSE's default time integration, implicit Euler, is first-order accurate in
time. The larger the time step, the further the answer is from the converged
one.

!style-end!

!training csv-check id=heat-transfer-step04-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_dt1000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| `dt` | Midpoint at `end_time = 2000` |
| -: | -: |
| 1000 | 344.7456 |
| 100 | 349.2314 |
| 10 | 349.5177 |

The values converge as `dt` shrinks. The exact value, from the analytic
solution used in G1, is 349.5422.

!style-end!

!training-end!

!training! substep id=step04-substep-4 title='Full-profile check at a new time' requires='heat-transfer-step04-substep04'

Use `end_time = 1000`, a third time distinct from Substeps 1 and 2, with
`dt = 100`, and record the full five-point temperature profile at that time.

Upload the CSV file of this run.

!style! class=moose-training-hint

At an earlier time the bar has warmed less. Each interior temperature should
lie below its steady-state value.

!style-end!

!training csv-check id=heat-transfer-step04-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step04/gold/step04_t1000_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile at `end_time = 1000` is 300, 320.0806, 342.9978, 370.0164, 400.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step03.md next=tutorials/training/fundamentals/step05.md
