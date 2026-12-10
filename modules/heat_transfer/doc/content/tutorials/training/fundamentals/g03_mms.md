# G3: Method of Manufactured Solutions

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- explain what the Method of Manufactured Solutions (MMS) is, and how it
  differs from comparing against a naturally-occurring analytic solution;
- derive the source term required to make a chosen, arbitrary function
  satisfy a governing equation exactly; and
- explain why MMS remains useful even for problems with no convenient
  closed-form solution of their own.

## What MMS actually is

G1 compared a MOOSE run against an analytic solution that happened to
exist for that specific physical problem. G2 used a source term chosen
because the resulting problem happened to have NO exact polynomial
solution. MMS inverts this logic entirely: CHOOSE any convenient function
as the "solution" first, with no requirement that it correspond to a
physically meaningful problem at all, then DERIVE whatever source term
would be required to make the governing equation produce exactly that
function. This lets you test a code's correctness using an arbitrarily
complex, exactly-known answer, even for problems that have no convenient
closed form of their own.

## The manufactured solution for this exercise

```
T_mms(x) = 300 + 50*(x/L) + 40*sin(1.5*pi*x/L)
```

This is simply a chosen function -- it has no particular physical
meaning. It gives clean boundary values (`T(0)=300`, `T(L)=310`) with a
non-trivial curve in between.

!listing modules/heat_transfer/tutorials/training/fundamentals/g03/g03_start.i caption=Starting input file for G3 (the source term is already derived below).

The input also defines the manufactured solution as the function `exact_fn`
and reports the L2 error against it as `l2_error`, the measure G2 introduced.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-g03 title='G3 progress' completion=heat-transfer-g03-complete next=g04_conservation.html next_label='Continue to G4'

!training! substep id=g03-substep-1 title='Derive the required source term' requires='heat-transfer-g03-substep01'

Before running anything, derive the source term `Q(x)` that makes
`T_mms(x)` satisfy the steady governing equation
`k*d^2T/dx^2 + Q(x) = 0`. Your result has the form of an amplitude times a
sine function. Compare it with the `mms_source_fn` in the input file, and
enter the amplitude.

!style! class=moose-training-hint

The linear part of `T_mms` contributes nothing to the second derivative.
Differentiate the sine term twice, and multiply by the conductivity.

!style-end!

!training check id=heat-transfer-g03-substep01 question='Enter the amplitude of the source term Q(x) that you derived.' answer=888264.4 tolerance=1

!style! class=moose-training-solution

Differentiating `T_mms(x) = 300 + 50*(x/L) + 40*sin(1.5*pi*x/L)` twice gives
`-40*(1.5*pi/L)^2*sin(1.5*pi*x/L)`. The source is therefore
`Q(x) = k*40*(1.5*pi/L)^2*sin(1.5*pi*x/L)`. With `k=10` and `L=0.1` this is
`888264.3961 * sin(47.123890 * x)`, which is what the input file provides.

!style-end!

!training-end!

!training! substep id=g03-substep-2 title='Run and verify against the manufactured solution' requires='heat-transfer-g03-substep02'

Run `g03_start.i` as given and record the full five-point profile.
Compare it with `T_mms(x)` evaluated at the same points. A correctly
implemented input file should match closely.

Upload the CSV file of this run.

!style! class=moose-training-hint

Evaluate `T_mms` at the five sample points by hand before you look at the
CSV file.

!style-end!

!training csv-check id=heat-transfer-g03-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/g03/gold/g03_start_out.csv columns='T_x000 T_x025 T_x050 T_x075 T_x100' absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| x | Manufactured solution | MOOSE, `nx = 20` |
| -: | -: | -: |
| 0.025 | 349.455181 | 349.455282 |
| 0.050 | 353.284271 | 353.284374 |
| 0.075 | 322.192663 | 322.192694 |

The frequency `1.5*pi/L` was chosen so that the sine term is not zero at the
sample points. With `sin(2*pi*x/L)`, three of the five points would see no
contribution from it, and a wrong source term could go unnoticed.

!style-end!

!training-end!

!training! substep id=g03-substep-3 title='Confirm convergence toward the manufactured solution' requires='heat-transfer-g03-substep03'

Refine the mesh with `nx = 40` and `nx = 80`, and watch the `l2_error`
postprocessor, the same measure G2 used. This connects MMS back to G2's
convergence study: MMS gives an exact target to converge toward, for a
problem you chose yourself.

Upload the CSV file of the run with `nx = 40`.

!style! class=moose-training-hint

As in G2, halving the element size should cut the L2 error of linear
elements by about four.

!style-end!

!training csv-check id=heat-transfer-g03-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/g03/gold/g03_nx40_out.csv columns='l2_error' absolute_tolerance=0 relative_tolerance=0.001

!style! class=moose-training-solution

| `nx` | `l2_error` |
| -: | -: |
| 20 | 0.00584199 |
| 40 | 0.00146237 |
| 80 | 0.000365715 |

The error falls by a factor of 3.99 and then 4.00, the second-order rate
expected of linear elements.

!style-end!

!training-end!

!training! substep id=g03-substep-4 title='Reflect on why this matters for code you cannot otherwise verify' requires='heat-transfer-g03-substep04'

G1's analytic solution only existed because that particular transient
problem happens to have a known closed form. Most real problems you will
eventually work on (nonlinear material properties, complex geometries,
coupled physics) do not have this luxury. Explain, in your own words,
why MMS lets you verify a numerical implementation's correctness even
when no naturally occurring exact solution exists for the problem you
actually care about.

!style! class=moose-training-hint

Think about which comes first in MMS, the solution or the problem.

!style-end!

!training placeholder-check id=heat-transfer-g03-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

In MMS the solution is chosen first, and the source term that makes it
satisfy the governing equation is derived from it. Any smooth function can
therefore serve as an exact solution, so every term of an implementation can
be tested for its expected order of accuracy, including terms that no known
analytic solution exercises.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/g02_convergence.md next=tutorials/training/fundamentals/g04_conservation.md
