# Step 2: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step02.md).

## Hint 1: Physics

With no volumetric source anywhere in the bar, the temperature gradient is
constant along its entire length — exactly as in Step 1. The difference
here is *how* that gradient gets set: instead of prescribing a second
temperature, you prescribe the flux that produces it directly.

For this kernel's weak form, a `NeumannBC`'s `value` setting equals
`k * dT/dx` evaluated at the boundary where it is applied (using the
boundary's outward normal direction). Because the gradient is constant
everywhere in this source-free bar, that same relationship lets you solve
for the flux value needed to reach any target right-boundary temperature:

!equation
\text{value} = k \cdot \frac{T(L) - T(0)}{L}.

## Hint 2: MOOSE system

Boundary conditions are defined inside the `[BCs]` block, same as Step 1. A
prescribed flux can be imposed using `NeumannBC`.

## Hint 3: Required information

The new boundary-condition object must specify:

- the temperature variable;
- the right boundary;
- the prescribed flux value; and
- the boundary-condition type.

## Reference solution

This implementation reproduces the Step 1 baseline profile using a flux
boundary condition instead of a second fixed temperature.

!listing modules/heat_transfer/tutorials/training/fundamentals/step02/step02_solution.i caption=Reference Step 2 solution (reproduces the Step 1 baseline).

## A note on signs: NeumannBC `value` versus `q_x`

Step 1's conductivity investigation defined `q_x = -k * (T(L) - T(0)) / L`,
the physical heat flux in the `+x` direction, and found `q_x = -10000` for
this same baseline case (`k=10`). This exercise's `NeumannBC` `value` is
`+10000` for that identical case. These are not in conflict — they are
negatives of each other by definition. `q_x` is the physical flux in the
`+x` direction; a MOOSE `NeumannBC`'s `value` is `k` times the outward-normal
gradient at the boundary it is applied to, which is the negative of that
physical flux at a boundary whose outward normal points in `+x`. Both
describe the same underlying physics; only the sign convention differs,
which is itself part of this exercise's point: a flux boundary condition and
a fixed-temperature boundary condition describe the same physics through
different mechanisms, and even two flux-based descriptions can differ in
sign convention depending on what, exactly, each one is measuring.

## Flux-value investigation

!equation
\text{value} = k \cdot \frac{T(L) - 300}{0.1}, \quad k = 10 \text{ W/m-K}

| Right-boundary flux value | Midpoint temperature | Right-boundary temperature |
| -: | -: | -: |
| 0 | 300 | 300 |
| 5000 | 325 | 350 |
| 10000 (baseline) | 350 | 400 |
| 15000 | 375 | 450 |
| 8000 | 340 | 380 |

## Energy-balance investigation

Because there is no source anywhere in the bar, the flux computed at the
left boundary (`q_left`, via `SideDiffusiveFluxAverage`) must equal the flux
imposed at the right boundary in magnitude, for any of the cases above — a
direct, checkable statement of steady-state energy conservation. For the
baseline case, `q_left` should report a magnitude of 10000 W/m^2, matching
the imposed `NeumannBC` value exactly.

## A note on how these values were derived

The expected values on this page and in the exercise's checks were derived
analytically from the governing equation, not produced by running MOOSE
in the environment that assembled this exercise. See
`step02/gold/PROVENANCE.md` in the package for the full derivation and the
specific conditions under which this kind of analytic shortcut is valid.
If you find a discrepancy between these values and an actual MOOSE run of
the input files above, trust the MOOSE run and report the discrepancy —
it would mean either this page's derivation or the input file itself has
an error that is worth tracking down.

!content pagination previous=tutorials/training/fundamentals/step02.md next=tutorials/training/fundamentals/step03.md
