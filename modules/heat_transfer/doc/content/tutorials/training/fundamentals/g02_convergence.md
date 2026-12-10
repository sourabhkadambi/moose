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

The steady exercises so far in this module have solutions that linear
finite elements reproduce exactly at the mesh nodes, at any mesh resolution.
That is why the sampled temperatures in Steps 1-3 could be checked so
precisely. The same property makes those problems poor choices for THIS
exercise: at the sample points there is no discretization error to observe
shrinking.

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

## What `l2_error` measures

`ElementL2FunctorError` integrates the squared difference between the
computed and the exact temperature over the whole two-dimensional mesh, which
is 0.1 long and 0.02 high, using the element quadrature rule, and returns the
square root. The value therefore depends on the size of the domain. The
convergence ratios, meaning how much the error shrinks when the mesh is
refined, do not, and they are the result that matters in this exercise.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-g02 title='G2 progress' completion=heat-transfer-g02-complete next=g03_mms.html next_label='Continue to G3'

!training! substep id=g02-substep-1 title='Baseline: linear elements' requires='heat-transfer-g02-substep01'

Run `g02_start.i` as given (`nx = 10`, linear elements) and find the
`l2_error` value in the CSV file.

Upload the CSV file of this run.

!style! class=moose-training-hint

The input runs as given. The quantity that matters here is the `l2_error`
column, not the temperatures at the sample points.

!style-end!

!training csv-check id=heat-transfer-g02-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/g02/gold/g02_start_out.csv columns='l2_error' absolute_tolerance=0 relative_tolerance=0.001

!style! class=moose-training-solution

`l2_error` is 0.0259280 with 10 linear elements.

!style-end!

!training-end!

!training! substep id=g02-substep-2 title='Refine the mesh' requires='heat-transfer-g02-substep02'

Make two more copies with `nx = 20` and `nx = 40` (keeping linear
elements). The L2 error should shrink by roughly a factor of 4 each time
the mesh is refined by a factor of 2. This is the signature of
second-order (`O(h^2)`) spatial accuracy, the expected rate for linear
elements.

Upload the CSV file of the run with `nx = 40`.

!style! class=moose-training-hint

Halving the element size should cut the error of linear elements by about
four. Divide each error by the next one to see the ratio.

!style-end!

!training csv-check id=heat-transfer-g02-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/g02/gold/g02_nx40_out.csv columns='l2_error' absolute_tolerance=0 relative_tolerance=0.001

!style! class=moose-training-solution

| `nx` | `l2_error` | Ratio to the next finer mesh |
| -: | -: | -: |
| 10 | 0.0259280 | 3.99 |
| 20 | 0.00649712 | 4.00 |
| 40 | 0.00162523 | |

!style-end!

!training-end!

!training! substep id=g02-substep-3 title='Switch to quadratic elements' requires='heat-transfer-g02-substep03'

Make a new copy of the ORIGINAL `nx = 10` case, this time setting the
`[Variables]` block's `order` to `SECOND` instead of `FIRST` and adding
`elem_type = QUAD9` to the mesh generator. Compare the resulting `l2_error`
against Substep 1's linear result at the same mesh resolution.

Upload the CSV file of this run.

!style! class=moose-training-hint

A second-order variable needs second-order elements, so both changes are
required. If MOOSE stops with an error saying that the finite element only
supports order 1 on `QUAD4` elements, the mesh still has four-node elements.

!style-end!

!training csv-check id=heat-transfer-g02-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/g02/gold/g02_quad9_nx10_out.csv columns='l2_error' absolute_tolerance=0 relative_tolerance=0.001

!style! class=moose-training-solution

`l2_error` is 0.000471033 with 10 quadratic elements, 55 times smaller than
with 10 linear elements.

!style-end!

!training-end!

!training! substep id=g02-substep-4 title='Refine the quadratic mesh too' requires='heat-transfer-g02-substep04'

Make one more copy with quadratic elements, this time at `nx = 20`. The
error should shrink by roughly a factor of 8 this time (not 4). This is the
signature of third-order (`O(h^3)`) accuracy, one full order better than
linear elements, for the same mesh refinement.

Upload the CSV file of this run.

!style! class=moose-training-hint

Keep both the `SECOND` order and the `QUAD9` element type from Substep 3, and
change only `nx`.

!style-end!

!training csv-check id=heat-transfer-g02-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/g02/gold/g02_quad9_nx20_out.csv columns='l2_error' absolute_tolerance=0 relative_tolerance=0.001

!style! class=moose-training-solution

`l2_error` is 0.0000589459 with 20 quadratic elements, 7.99 times smaller
than with 10.

The values in this exercise are for the two-dimensional mesh in
`g02_start.i`. The error norm is an integral over the whole domain, so
changing `ymax` changes it. The convergence ratios do not change.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/g01_analytic_transient.md next=tutorials/training/fundamentals/g03_mms.md
