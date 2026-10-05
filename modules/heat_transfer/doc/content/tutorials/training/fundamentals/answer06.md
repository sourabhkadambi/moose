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

## Why there are no specific numeric answers on this page

This problem is genuinely nonlinear, so the exactness argument used for
Steps 1-3 does not apply, and this environment cannot run MOOSE to produce
real reference numbers instead. What can be said with confidence,
qualitatively:

- The profile should still start at 300 K and end at 400 K (the fixed
  boundary values are unaffected by how conductivity varies in between),
  but the points in between should NOT fall on the straight line
  connecting those two end points the way they did in Steps 1 and 2.
- Because conductivity INCREASES with temperature here, and higher
  temperature occurs on the right half of the bar, that half should
  conduct heat slightly more easily than the left half — which tends to
  flatten the profile somewhat on the right and steepen it somewhat on
  the left, relative to the straight-line baseline. If your profile curves
  the opposite way, double-check the sign and form of your expression.
- The nonlinear iteration count should be higher than 1 (the constant-
  conductivity baseline's typical count), and should generally increase
  further as Substep 2 and Substep 3 make the dependence and the
  temperature range larger.

!content pagination previous=tutorials/training/fundamentals/step06.md next=tutorials/training/fundamentals/g01_analytic_transient.md
