# P2: NAFEMS T3 Transient-Conduction Benchmark

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- set up and run a real, published, industry-standard verification
  benchmark;
- apply a time-varying (not just a step-change) boundary condition; and
- interpret a benchmark's own documented sensitivity to mesh and element
  choice, distinguishing "my result differs from the target because this
  benchmark is known to be mesh-sensitive" from "my input file is wrong."

## A note on this exercise's reference value

Unlike every other exercise in this module, this one is NOT derived by this
training. It reproduces a published benchmark from "The Standard NAFEMS
Benchmarks" (NAFEMS, 1990), commonly known as "T3". The target value, 36.60,
is the benchmark's own reference solution at 32 seconds. The check in
Substep 1 grades what MOOSE computes for the input as given, 36.89, which is
0.8 percent above the target. MOOSE's own published verification of this
benchmark reports results from 1.9 percent below to 10.1 percent above the
target, depending on mesh and element choice. See `gold/PROVENANCE.md` for
the specification.

## The problem

A bar, 0.1 m long, initially at `T=0` everywhere. One end is held fixed
at `T=0`; the other is driven by a time-varying boundary condition,
`T = 100*sin(pi*t/40)`, rather than the step changes used everywhere
else in this module. The target is the temperature at `x=0.08 m`, 32
seconds into the simulation.

!listing modules/heat_transfer/tutorials/training/fundamentals/p02/p02_start.i caption=Starting input file for P2.

This is the first exercise in this module using `FunctionDirichletBC`
-- a boundary condition whose value comes from a function of time (and
optionally space) rather than a single fixed number.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-p02 title='P2 progress' completion=heat-transfer-p02-complete next=p03_convection_radiation.html next_label='Continue to P3'

!training! substep id=p02-substep-1 title='Run the benchmark as specified' requires='heat-transfer-p02-substep01'

Run `p02_start.i` as given. Record the temperature at `x=0.08 m` at the
end of the simulation, and work out how far it is from the target of 36.60.

Upload the CSV file of this run.

!style! class=moose-training-hint

The input runs as given. The target location is `x = 0.08` and the run ends
at 32 seconds, so the value you need is `T_x008` in the CSV file.

!style-end!

!training csv-check id=heat-transfer-p02-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p02/gold/p02_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

MOOSE gives 36.8931, which is 0.8 percent above the target of 36.60.

MOOSE's own published verification results for this benchmark:

| Element type | Coarse mesh (5 elements) | Fine mesh (10 elements) |
| - | -: | -: |
| Linear | 40.3 (10.1% high) | 36.9 (0.8% high) |
| Quadratic | 35.9 (1.9% low) | 36.1 (1.4% low) |

!style-end!

!training-end!

!training! substep id=p02-substep-2 title='Refine the mesh' requires='heat-transfer-p02-substep02'

Make a copy with `nx = 20` (double the original) and compare your result
to Substep 1's. Decide whether refining the mesh moved the result closer to
36.60.

Upload the CSV file of this run.

!style! class=moose-training-hint

Change only `nx`, and keep `dt` at 1.

!style-end!

!training csv-check id=heat-transfer-p02-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/p02/gold/p02_nx20_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

With `nx = 20` MOOSE gives 36.2880, and with `nx = 40` it gives 36.1529.
Refining the mesh alone does not bring the result steadily closer to 36.60.
What remains is time-stepping error. Refining the mesh and the time step
together approaches the target: 40 quadratic elements with `dt = 0.0625`
give 36.57.

!style-end!

!training-end!

!training! substep id=p02-substep-3 title='Compare linear and quadratic elements' requires='heat-transfer-p02-substep03'

Make a copy of the original (`nx = 10`) case with the `[Variables]`
block's `T` set to `order = SECOND` and with `elem_type = QUAD9` added to
the mesh generator. Compare the result with the linear-element baseline from
Substep 1.

Upload the CSV file of this run.

!style! class=moose-training-hint

A second-order variable needs second-order elements, so both changes are
required.

!style-end!

!training csv-check id=heat-transfer-p02-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/p02/gold/p02_quad9_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

With 10 quadratic elements MOOSE gives 36.0940, matching the 36.1 in MOOSE's
published results. It is further from the target than the linear result on
the same mesh, because the linear result benefits from two errors of opposite
sign that partly cancel.

!style-end!

!training-end!

!training! substep id=p02-substep-4 title='Reflect on verification against a published, external benchmark' requires='heat-transfer-p02-substep04'

Every other exercise in this module compared against a reference derived
specifically for that exercise. This one compares against an external,
independently published standard that exists regardless of this
training. Explain why verifying against an external, community-recognized
benchmark like this one is valuable in a way that an internally derived
reference (like G1's analytic solution) is not, even though both are
legitimate verification techniques.

!style! class=moose-training-hint

Think about who defined the problem and who else has solved it.

!style-end!

!training placeholder-check id=heat-transfer-p02-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

An external benchmark is defined and solved by others. Agreement with it
cannot be an artifact of your own derivation, and the result can be compared
directly with other codes. An internally derived reference shares the
assumptions of whoever derived it.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/p01_composite_wall.md next=tutorials/training/fundamentals/p03_convection_radiation.md
