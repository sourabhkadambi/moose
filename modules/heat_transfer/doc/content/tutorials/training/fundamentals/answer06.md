# Step 6: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step06.md).

## Hint 1: Physics

When conductivity is constant, the steady 1D conduction equation reduces to
`T'' = 0` — a linear equation whose solution is always a straight line,
regardless of the conductivity's value (Steps 1 and 2 relied on exactly
this). Once conductivity depends on temperature, the governing equation
becomes:

!equation
\frac{d}{dx}\left(k(T) \frac{dT}{dx}\right) = 0,

which is nonlinear in `T`, because `k` itself is now a function of the
unknown. The resulting profile is no longer a straight line in general.

## Hint 2: MOOSE system

The conductivity is still provided inside the `[Materials]` block, but
instead of a constant value, it is defined as an expression in the
temperature variable. A material type that accepts a formula and
automatically supplies its derivative (needed for an efficient, accurate
Newton solve) is appropriate here.

## Hint 3: Required information

The new material must specify:

- the property name it is providing (`thermal_conductivity`, matching
  what the `HeatConduction` kernel and other objects expect);
- which variable(s) the formula depends on; and
- the formula itself.

## Reference solution (Substep 1)

!listing modules/heat_transfer/tutorials/training/fundamentals/step06/step06_solution.i caption=Reference Step 6 solution (Substep 1, 0.2%/K dependence).

## Reference values

Despite this problem's nonlinearity, it has an exact closed-form solution
via the classical Kirchhoff transform (see `gold/PROVENANCE.md` for the
full derivation) -- this exercise's checks now use these real values,
not the development unlock code.

| Case | Full profile (x = 0, 0.025, 0.05, 0.075, 0.1) |
| - | - |
| Substep 1 (0.2%/K, 300-400 K) | 300.0000, 326.7827, 352.2681, 376.6281, 400.0000 |
| Substep 2 / 4 (1%/K, 300-400 K) | 300.0000, 332.2876, 358.1139, 380.2776, 400.0000 |
| Substep 3 (1%/K, 300-800 K) | 300.0000, 512.2499, 630.1163, 722.0153, 800.0000 |

A few qualitative patterns worth confirming your own results also show:

- Every profile above still starts and ends at the fixed boundary values,
  but the interior points sit ABOVE the straight line Step 1's constant
  conductivity would have given for the same boundary values (compare
  Substep 1's 352.2681 at the midpoint against Step 1's exactly-linear
  350.0000) -- conductivity increasing toward the hot end lets that
  region conduct more easily, which "fills in" the temperature there
  faster than a straight line would.
- The nonlinear iteration count should be higher than 1 (the constant-
  conductivity baseline's typical count), and should generally increase
  further as Substep 2 and Substep 3 make the dependence and the
  temperature range larger -- this specific count is genuinely
  solver-dependent and not something this derivation predicts, which is
  why it remains an ungraded, qualitative comparison in the exercise
  itself.

!content pagination previous=tutorials/training/fundamentals/step06.md next=tutorials/training/fundamentals/g01_analytic_transient.md
