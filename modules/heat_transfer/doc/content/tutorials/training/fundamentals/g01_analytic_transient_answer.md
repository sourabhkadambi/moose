# G1: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g01_analytic_transient.md).

## Hint 1: Why this problem has a known analytic solution

Writing `theta = (T - 300) / (400 - 300)` turns the boundary conditions
into the simple, dimensionless form `theta(0,t) = 0`, `theta(L,t) = 1`,
`theta(x,0) = 0`. Splitting `theta` into a steady part (`x/L`, which
alone satisfies the boundary conditions) plus a transient correction that
must decay to zero gives a standard Fourier sine series for the
correction term -- this is a textbook separation-of-variables result, not
something unique to this exercise.

## Hint 2: What the series formula is telling you physically

Each term in the series decays at its own rate
(`exp(-n^2*pi^2*alpha*t/L^2)`), with higher-order terms (larger `n`)
decaying MUCH faster than the first term. This is why, at long times,
only the steady part (`x/L`) and perhaps the first correction term
matter at all -- the solution smooths out quickly, which is exactly why
Step 4 Substep 2's long-time case already looked essentially like the
pure steady-state answer.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_solution.i caption=Reusing Step 4's exact input file (Substep 1 uses it unmodified).

The analytic reference at `end_time = 2000`, `x = 0.05`: **349.5422 K**.

The analytic reference profile at `end_time = 500`:
300.0000, 312.1195, 331.4611, 361.6617, 400.0000.

See `gold/PROVENANCE.md` for the full series formula, its truncation
verification, and the convergence table referenced in Substep 2.

## Why the checks above use a wide tolerance, same as Step 4

Even though this exercise's REFERENCE value comes from a rigorous
analytic solution (a stronger basis than Step 4's own numerical solver),
the CHECK still compares against your own MOOSE run's numerical output,
which still depends on MOOSE's actual time-integration scheme. That
uncertainty doesn't go away just because the reference is better -- it's
a property of what you're comparing TO your reference, not of the
reference itself.

!content pagination previous=tutorials/training/fundamentals/g01_analytic_transient.md next=tutorials/training/fundamentals/g02_convergence.md
