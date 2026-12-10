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

!training sequence id=heat-transfer-p02 title='P2 progress' completion=heat-transfer-p02-complete next=p03_convection_radiation.html next_label='Continue to P3'

!training! substep id=p02-substep-1 title='Run the benchmark as specified' requires='heat-transfer-p02-substep01'

Run `p02_start.i` as given. Record the temperature at `x=0.08 m` at the
end of the simulation, and work out how far it is from the target of 36.60.

!training check id=heat-transfer-p02-substep01 question='Enter the computed temperature, in degrees, at the benchmarks target location and time.' answer=36.8931 tolerance=0.01 reveal=p02_nafems_t3_answer.html

!training-end!

!training! substep id=p02-substep-2 title='Refine the mesh' requires='heat-transfer-p02-substep02'

Make a copy with `nx = 20` (double the original) and compare your result
to Substep 1's. Refining the mesh alone does not bring the result steadily
closer to 36.60. With `dt = 1` it moves from 36.89 to 36.29, and to 36.15
with `nx = 40`. What remains is time-stepping error. Refining the mesh and
the time step together approaches the target: 40 quadratic elements with
`dt = 0.0625` give 36.57.

!training placeholder-check id=heat-transfer-p02-substep02 question='Confirm whether refining the mesh moved your result closer to 36.60, then enter the development unlock code to continue.'

!training-end!

!training! substep id=p02-substep-3 title='Compare linear and quadratic elements' requires='heat-transfer-p02-substep03'

Make a copy of the original (`nx = 10`) case with the `[Variables]`
block's `T` set to `order = SECOND` and with `elem_type = QUAD9` added to
the mesh generator. A second-order variable needs second-order elements.
MOOSE's own published results for
this benchmark show quadratic elements performing differently than
linear ones even at the same coarse mesh resolution -- sometimes closer
to the target, sometimes not, depending on the specific problem.

!training placeholder-check id=heat-transfer-p02-substep03 question='Compare your quadratic-element result to the linear-element baseline from Substep 1, then enter the development unlock code to continue.'

!training-end!

!training! substep id=p02-substep-4 title='Reflect on verification against a published, external benchmark' requires='heat-transfer-p02-substep04'

Every other exercise in this module compared against a reference derived
specifically for that exercise. This one compares against an external,
independently-published standard that exists regardless of this
training. Explain why verifying against an external, community-recognized
benchmark like this one is valuable in a way that an internally-derived
reference (like G1's analytic solution) is not, even though both are
legitimate verification techniques.

!training placeholder-check id=heat-transfer-p02-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/p01_composite_wall.md next=tutorials/training/fundamentals/p03_convection_radiation.md
