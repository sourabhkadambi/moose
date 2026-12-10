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

## Guided exercise

!training sequence id=heat-transfer-g03 title='G3 progress' completion=heat-transfer-g03-complete next=g04_conservation.html next_label='Continue to G4'

!training! substep id=g03-substep-1 title='Derive the required source term' requires='heat-transfer-g03-substep01'

Before running anything, derive the source term `Q(x)` that makes
`T_mms(x)` satisfy the steady governing equation
`k*d^2T/dx^2 + Q(x) = 0`. The linear part of `T_mms` contributes nothing
to the second derivative -- only the sinusoidal part matters. Compute
`Q(x)` yourself, then compare your result to the provided input file's
`mms_source_fn` before moving on.

!training placeholder-check id=heat-transfer-g03-substep01 question='Derive Q(x) by hand and compare it to the input files source function, then enter the development unlock code to continue.' reveal=g03_mms_answer.html

!training-end!

!training! substep id=g03-substep-2 title='Run and verify against the manufactured solution' requires='heat-transfer-g03-substep02'

Run `g03_start.i` as given and record the full five-point profile.
Compare it directly against `T_mms(x)` evaluated at the same points --
a correctly-implemented input file should match closely.

!training csv-check id=heat-transfer-g03-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/g03/gold/g03_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=g03_mms_answer.html

!training-end!

!training! substep id=g03-substep-3 title='Confirm convergence toward the manufactured solution' requires='heat-transfer-g03-substep03'

Refine the mesh (try `nx = 40` and `nx = 80`) and confirm the midpoint
value gets progressively closer to the exact manufactured value,
353.284271 K, the way G2's convergence study showed error shrinking with
mesh refinement. This connects MMS directly back to G2's convergence
concept: MMS gives you an exact target to converge toward, for a problem
you chose yourself rather than one that happened to already have a known
solution.

!training placeholder-check id=heat-transfer-g03-substep03 question='Confirm your results get closer to the exact manufactured value as the mesh is refined, then enter the development unlock code to continue.'

!training-end!

!training! substep id=g03-substep-4 title='Reflect on why this matters for code you cannot otherwise verify' requires='heat-transfer-g03-substep04'

G1's analytic solution only existed because that particular transient
problem happens to have a known closed form. Most real problems you will
eventually work on (nonlinear material properties, complex geometries,
coupled physics) do not have this luxury. Explain, in your own words,
why MMS lets you verify a numerical implementation's correctness even
when no naturally-occurring exact solution exists for the problem you
actually care about.

!training placeholder-check id=heat-transfer-g03-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/g02_convergence.md next=tutorials/training/fundamentals/g04_conservation.md
