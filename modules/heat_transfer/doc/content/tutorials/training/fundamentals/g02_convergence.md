# G2: Mesh and Element-Order Convergence

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- explain why a problem with an exact polynomial solution cannot
  demonstrate mesh convergence, and design a problem that can;
- observe, quantitatively, how discretization error shrinks as a mesh is
  refined; and
- compare linear and quadratic element accuracy for the same problem.

## The problem

Every exercise so far in this module has an exact solution that linear
finite elements represent PERFECTLY, at any mesh resolution -- this is
exactly why Steps 1-3 could be checked so precisely. That same property
makes those problems useless for THIS exercise: there is no
discretization error to observe shrinking.

This exercise uses a new, manufactured problem instead: a bar fixed at
300 K on both ends, with an internal sinusoidal heat source chosen so the
exact solution is `T(x) = 300 + 100*sin(pi*x/L)` -- a smooth curve
peaking at exactly 400 K in the middle, which linear (and quadratic)
elements can only approximate, not represent exactly.

!listing modules/heat_transfer/tutorials/training/fundamentals/g02/g02_start.i caption=Starting input file for G2.

## A note on why point values were NOT used to check convergence

An earlier version of this exercise considered checking convergence using
simple point-value comparisons (the same approach every other exercise in
this module uses). This turns out to be a poor choice here: whether a
sample point happens to land exactly on a mesh node matters enormously
for how fast it appears to converge, producing confusing, inconsistent
results rather than a clean trend. Instead, this exercise asks MOOSE to
compute a genuine L2 error norm directly, which averages over the whole
domain and gives a clean, reliable convergence signal.

## A note on this exercise's two genuine uncertainties

This exercise carries two distinct uncertainties, more than any other
exercise in this module -- both are explained fully in
`gold/PROVENANCE.md`, and both have a specific diagnostic built into the
checks below:

1. The `ElementL2FunctorError` postprocessor's existence was confirmed
   directly in MOOSE's own source code, but it belongs to a relatively
   modern part of MOOSE ("Functors"), so it may not exist in an older
   MOOSE version.
2. The exact numeric value of an L2 error norm depends on a
   normalization convention (whether the result is divided by the domain
   length) that was assumed, not confirmed. If your value is consistently
   about 3.16 times smaller than this exercise's reference values, that
   is the likely explanation.

**The convergence RATIOS themselves (how much the error shrinks when the
mesh is refined) are robust to both of these uncertainties** and are the
most trustworthy part of this exercise.

## Guided exercise

!training sequence id=heat-transfer-g02 title='G2 progress' completion=heat-transfer-g02-complete next=g03_mms.html next_label='Continue to G3'

!training! substep id=g02-substep-1 title='Baseline: linear elements' requires='heat-transfer-g02-substep01'

Run `g02_start.i` as given (`nx = 10`, linear elements). Record the
`l2_error` postprocessor's value.

!training check id=heat-transfer-g02-substep01 question='Enter the computed l2_error value.' answer=0.20089160 tolerance=0.03 reveal=g02_convergence_answer.html

!training-end!

!training! substep id=g02-substep-2 title='Refine the mesh' requires='heat-transfer-g02-substep02-n20 heat-transfer-g02-substep02-n40'

Make two more copies with `nx = 20` and `nx = 40` (keeping linear
elements). The L2 error should shrink by roughly a factor of 4 each time
the mesh is refined by a factor of 2 -- this is the signature of
second-order (`O(h^2)`) spatial accuracy, the expected rate for linear
elements.

!training check id=heat-transfer-g02-substep02-n20 question='Enter the l2_error value at a mesh resolution of nx 20.' answer=0.05032988 tolerance=0.0075

!training check id=heat-transfer-g02-substep02-n40 question='Enter the l2_error value at a mesh resolution of nx 40.' answer=0.01258917 tolerance=0.0019

!training-end!

!training! substep id=g02-substep-3 title='Switch to quadratic elements' requires='heat-transfer-g02-substep03'

Make a new copy of the ORIGINAL `nx = 10` case, this time setting the
`[Variables]` block's `order` to `SECOND` instead of `FIRST`. Compare the
resulting `l2_error` against Substep 1's linear result at the same mesh
resolution.

!training check id=heat-transfer-g02-substep03 question='Enter the l2_error value for a mesh resolution of nx 10 with quadratic elements.' answer=0.00398107 tolerance=0.0006 reveal=g02_convergence_answer.html

!training-end!

!training! substep id=g02-substep-4 title='Refine the quadratic mesh too' requires='heat-transfer-g02-substep04'

Make one more copy with quadratic elements, this time at `nx = 20`. The
error should shrink by roughly a factor of 8 this time (not 4) -- the
signature of third-order (`O(h^3)`) accuracy, one full order better than
linear elements, for the same mesh refinement.

!training check id=heat-transfer-g02-substep04 question='Enter the l2_error value for a mesh resolution of nx 20 with quadratic elements.' answer=0.00049819 tolerance=0.00007

!training-end!

!content pagination previous=tutorials/training/fundamentals/g01_analytic_transient.md next=tutorials/training/fundamentals/g03_mms.md
