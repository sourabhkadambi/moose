# Step 3: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step03.md).

## Hint 1: Physics

With a uniform volumetric source `Q` and both ends held at the same fixed
temperature `T0`, the steady 1D conduction equation `-k T'' = Q` has the
closed-form solution

!equation
T(x) = T_0 + \frac{Q}{2k} x (L - x),

a parabola (a symmetric "tent" shape) rather than the straight line seen
in Steps 1 and 2. Its peak occurs at the midpoint:

!equation
T_{peak} = T_0 + \frac{Q L^2}{8k}.

## Hint 2: MOOSE system

A volumetric source term is added inside the `[Kernels]` block, alongside
the existing `HeatConduction` kernel — both contribute to the same
residual equation. `BodyForce` is a general-purpose kernel for exactly
this kind of prescribed source.

## Hint 3: Required information

The new kernel must specify:

- the variable it applies to;
- the source magnitude; and
- the kernel type.

## Reference solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step03/step03_solution.i caption=Reference Step 3 solution.

## Source-strength investigation

!equation
T_{peak} = 300 + Q \times 0.000125 \quad (k=10,\ L=0.1)

| Volumetric source | Peak temperature | q_left magnitude |
| -: | -: | -: |
| 400000 | 350 | 20000 |
| 800000 (baseline) | 400 | 40000 |
| 1200000 | 450 | 60000 |
| 1600000 | 500 | 80000 |

Doubling the source strength doubles the TEMPERATURE RISE above the
boundary value (not the absolute peak temperature itself) — notice the
excess above 300 K exactly doubles from 100 to 200 as the source doubles
from 800000 to 1600000, consistent with the solution's linear dependence
on `Q`.

## Energy-balance investigation

By symmetry, each boundary carries away exactly half of the total heat
generated in the bar. The relationship used here is

!equation
q_{boundary} = \frac{Q L}{2},

which is why `q_left`'s magnitude scales in exact proportion with the
source strength, at half the rate you might first expect (since the other
half leaves through the right boundary).

## A note on how these values were derived

As with Step 2, the expected values on this page were derived
analytically, not produced by running MOOSE in the environment that
assembled this exercise. This specific case (a constant volumetric source,
not just a source-free bar) was additionally checked with an independent
numerical finite-element calculation before being used here — see
`step03/gold/PROVENANCE.md` for that calculation and its result. If you
find a discrepancy between these values and an actual MOOSE run,
particularly a DIP instead of a peak, see the sign-convention note on the
exercise page before assuming this derivation is wrong.

!content pagination previous=tutorials/training/fundamentals/step03.md next=tutorials/training/fundamentals/step04.md
