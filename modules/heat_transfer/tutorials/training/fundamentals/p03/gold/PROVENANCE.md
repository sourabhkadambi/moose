# Provenance of P3's gold values

**These values were derived the same way as Step 5's -- by reducing the
nonlinear boundary energy balance to a single solvable equation -- not
by running MOOSE.** This exercise reuses Step 5's exact mathematical
approach and carries the exact same object-name uncertainty, at a
different, higher-temperature operating point specifically chosen to
illustrate radiation's increasing importance at high temperature.

## Why this exercise exists, distinct from Step 5

Step 5 established the method (convective and radiative boundary
conditions reduce to one solvable equation, since the interior stays
linear) at a moderate hot-end temperature (500 K). This exercise asks
the same KIND of question at a much higher temperature (800 K),
specifically to make a quantitative, engineering-relevant point: the
same emissivity and heat-transfer coefficient that gave radiation a
minority share of total heat loss at 500 K give it roughly HALF the
total at 800 K, because radiation scales with `T^4` while convection
scales linearly with `T`. This is directly relevant to nuclear fuel
performance applications (which this training is ultimately building
toward), where component temperatures are often high enough that
radiation cannot be neglected the way it often can be at room
temperature.

## Derivation

Same governing balance as Step 5:

```
k * (T_left - Ts) / L = h * (Ts - T_inf) + eps * sigma * (Ts^4 - T_surr^4)
```

With `k=10`, `L=0.1`, `T_left=800` (Step 5 used 500).

| Case | h | eps | T_inf/T_surr | Ts (K) | q_conv | q_rad | Radiation's share |
| - | -: | -: | -: | -: | -: | -: | -: |
| Substep 1 (this exercise, 800 K) | 20 | 0.8 | 300 | 651.5873 | 7031.7459 | 7809.5249 | 52.6% |
| For comparison, Step 5-style (500 K) | 20 | 0.8 | 300 | 453.7098 | 3074.1952 | 1554.8289 | 33.6% |
| Substep 3, low emissivity (eps=0.3) | 20 | 0.3 | 300 | 686.3557 | - | 3637.3219 | - |
| Substep 3, high emissivity (eps=0.9) | 20 | 0.9 | 300 | 646.0330 | - | 8476.0415 | - |

Substep 1's full five-point profile:
800.0000, 762.8968, 725.7936, 688.6905, 651.5873.

## What this does NOT cover (same caveats as Step 5)

This exercise reuses Step 5's same `ConvectiveHeatFluxBC` and radiative
boundary condition object names, carrying the exact same uncertainty
documented in `step05/gold/PROVENANCE.md` -- the radiative object's exact
name and parameter spelling (`RadiativeHeatFluxBC`, `emissivity`,
`Tinfinity`) is this exercise's best-effort guess, not independently
confirmed via source inspection the way some other objects in this
project have been.

## What to do before fully trusting this exercise

Run `p03_start.i` as given. If the solved surface temperature falls
strictly between 300 K and 800 K (physically required regardless of
which specific object implements the boundary condition), and increasing
emissivity moves it further from 800 K (compare the two Substep 3 cases
above), that is a strong sign the physics is behaving correctly even if
the exact numeric values differ somewhat from an object-naming mismatch.
