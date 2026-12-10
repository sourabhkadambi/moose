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

| Volumetric source | Peak temperature | Exact wall flux `Q*L/2` | `q_left` reported with `nx` 20 |
| -: | -: | -: | -: |
| 400000 | 350 | 20000 | 19000 |
| 800000 (baseline) | 400 | 40000 | 38000 |
| 1200000 | 450 | 60000 | 57000 |
| 1600000 | 500 | 80000 | 76000 |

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

which is why the wall flux scales in exact proportion with the source
strength, at half the rate you might first expect (since the other half
leaves through the right boundary).

The `q_left` postprocessor reports a smaller value than this exact wall flux.
`SideDiffusiveFluxAverage` uses the temperature gradient inside the boundary
element, which for linear elements is the gradient half an element away from
the wall. The reported value is therefore `Q*(L - h)/2`, where `h` is the
element length: 38000 for the baseline on 20 elements, 39000 on 40 elements
and 39500 on 80 elements. The difference halves each time the mesh is
doubled. The sampled temperatures are exact at the nodes on every mesh.

## How these values were obtained

The temperatures and exact wall fluxes on this page were derived analytically.
The temperatures agree with MOOSE output for the reference input, and the
`q_left` column is MOOSE output. The gold files used by the exercise's checks
are MOOSE output. See `step03/gold/PROVENANCE.md` for the derivation.

!content pagination previous=tutorials/training/fundamentals/step03.md next=tutorials/training/fundamentals/step04.md
