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

Unlike every other exercise in this module, this one is NOT derived by
this training -- it reproduces a real, published benchmark from "The
Standard NAFEMS Benchmarks" (NAFEMS, 1990), commonly known simply as
"T3." The target value (36.60) is the benchmark's own official reference
solution, not something computed for this exercise. See
`gold/PROVENANCE.md` for the full specification, a real discrepancy found
across independently-published sources (two different sources disagree
on whether the target time is 32 or 36 seconds -- this exercise follows
MOOSE's own stated convention of 32), and why this exercise's tolerance
is deliberately wide: MOOSE's own published verification results for
this exact benchmark range from -1.9% to +10.1% from the target,
depending on mesh and element choice.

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
end of the simulation.

!training check id=heat-transfer-p02-substep01 question='Enter the computed temperature, in degrees, at the benchmarks target location and time.' answer=36.60 tolerance=2.0 reveal=p02_nafems_t3_answer.html

!training-end!

!training! substep id=p02-substep-2 title='Refine the mesh' requires='heat-transfer-p02-substep02'

MOOSE's own published verification of this benchmark shows the result
getting closer to the target as the mesh is refined. Make a copy with
`nx = 20` (double the original) and compare your result to Substep 1's.

!training placeholder-check id=heat-transfer-p02-substep02 question='Confirm whether refining the mesh moved your result closer to 36.60, then enter the development unlock code to continue.'

!training-end!

!training! substep id=p02-substep-3 title='Compare linear and quadratic elements' requires='heat-transfer-p02-substep03'

Make a copy of the original (`nx = 10`) case with the `[Variables]`
block's `T` set to `order = SECOND`. MOOSE's own published results for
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
