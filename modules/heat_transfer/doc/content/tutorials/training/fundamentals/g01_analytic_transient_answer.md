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

## Comparing MOOSE with the analytic reference

The checks grade MOOSE's own output, to within 0.01 K. The comparison with
the analytic solution is the point of the exercise. All MOOSE values below
are for the 20-element mesh of the reference input.

Midpoint temperature at `end_time = 2000`:

| `dt` | MOOSE | Analytic | Difference |
| -: | -: | -: | -: |
| 1000 | 344.7456 | 349.5422 | -4.797 |
| 100 | 349.2314 | 349.5422 | -0.311 |
| 10 | 349.5177 | 349.5422 | -0.0245 |

The error falls by a factor of 15 and then 13 for each tenfold reduction in
`dt`, close to the factor of 10 expected of a first-order method.

Profile at `end_time = 500`:

| x | Analytic | MOOSE, `dt = 100` | MOOSE, `dt = 10` |
| -: | -: | -: | -: |
| 0.025 | 312.1195 | 311.0293 | 311.9776 |
| 0.050 | 331.4611 | 328.9227 | 331.1899 |
| 0.075 | 361.6617 | 358.9990 | 361.4186 |

!content pagination previous=tutorials/training/fundamentals/g01_analytic_transient.md next=tutorials/training/fundamentals/g02_convergence.md
