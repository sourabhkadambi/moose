# Provenance of P4's gold values

**These values come from the classical multi-region cylindrical
conduction solution with a uniform volumetric source, an exact analytic
result for this problem class, not from running MOOSE.**

## Why this problem has an exact solution

For steady, axisymmetric radial conduction with a uniform volumetric
heat source in the fuel region only, and no source in the gap or
cladding, each region's governing equation integrates in closed form:

**Fuel region** (`0 <= r <= r_fuel`, uniform source `q'''`):

```
(1/r) d/dr(r * k * dT/dr) + q''' = 0
```

Integrating once, with `dT/dr = 0` at `r=0` by symmetry (no heat crosses
the centerline):

```
dT/dr = -q''' * r / (2*k_fuel)
```

Integrating again gives the classical parabolic fuel temperature
profile:

```
T(r) = T_fuel_surface + q'''/(4*k_fuel) * (r_fuel^2 - r^2)
```

**Gap and cladding regions** (no source): the standard "no source"
cylindrical conduction result, with the same constant linear heat rate
`q' = q''' * pi * r_fuel^2` (all heat generated in the fuel must exit
through every surrounding region, by steady-state conservation) passing
through each:

```
T_outer - T_inner = -q' * ln(r_outer/r_inner) / (2*pi*k)
```

This is solved layer by layer, working inward from the fixed outer
cladding boundary temperature.

## This problem's specific values

Representative (rounded for pedagogical cleanliness, not a specific real
fuel design) PWR-like geometry and properties:

| Region | Inner radius (m) | Outer radius (m) | k (W/m-K) |
| - | -: | -: | -: |
| Fuel (UO2) | 0 | 0.0041 | 3.0 |
| Gap (helium) | 0.0041 | 0.0042 | 0.15 |
| Cladding (Zircaloy) | 0.0042 | 0.0048 | 16.0 |

Volumetric heat generation in the fuel: `q''' = 3.0e8 W/m^3`. Outer
cladding boundary (representing the coolant side, simplified to a fixed
value the same way Steps 1-3 started with fixed boundaries before
convection was introduced in Step 5): `T = 600 K`.

| Location | Temperature (K) |
| - | -: |
| Fuel centerline (r=0) | 1446.3736 |
| Fuel surface (r=0.00409, just inside the fuel/gap interface) | 1028.1711 |
| Gap, near cladding side (r=0.00419, just inside the gap/clad interface) | 661.1152 |
| Cladding outer surface (r=0.0048) | 600.0000 (fixed boundary) |

## A genuinely important, real engineering result that falls directly out of these numbers

The temperature drop across the gap (just 0.1 mm thick) is roughly
405 K, compared to only about 21 K across the cladding (0.6 mm thick --
six times thicker). This is not a coincidence of the chosen numbers; it
reflects a real and important fact in nuclear fuel performance: helium's
very low thermal conductivity means even a thin gas gap dominates a fuel
rod's total thermal resistance far more than the much thicker solid
cladding does. This is exactly why fuel performance codes like BISON
invest heavily in accurately modeling gap conductance and its evolution
over a fuel rod's lifetime (as the gap closes due to fuel swelling and
cladding creep) -- a small change in gap width has an outsized effect on
fuel temperature, as this exercise's own Substep 2 (gap closure)
demonstrates directly: halving the gap width (to 50 microns) drops the
fuel centerline temperature by over 200 K.

## A real mistake caught and fixed during this derivation

An initial choice of sample point for the gap's postprocessor
(`r=0.00421`) was actually just OUTSIDE the gap's own outer radius
(`0.0042`), placing it inside the cladding region instead. Evaluating the
gap's own temperature formula at this out-of-range point gave a
physically nonsensical result (a value LOWER than the fixed outer
boundary temperature, impossible given temperature must decrease
monotonically outward from the hot fuel centerline to the cooler
boundary). This was caught by checking the computed value against basic
physical sense (a sanity check this project applies throughout, not
unique to this exercise), not by a test, since this was an error in
exercise design rather than something a generic test could have flagged.
Corrected to `r=0.00419`, genuinely within the gap's valid range.

## What this does NOT cover -- the gap's physical representation

This exercise models the gap as a thin, solid, conducting annulus with
helium's own thermal conductivity -- a reasonable first-order
approximation of pure gas-gap conduction, but NOT the full
"gap heat transfer" treatment a real fuel-performance code like BISON
would use. A genuine BISON model accounts for additional effects this
simplification omits: radiative heat transfer across the gap at high
temperature, contact conductance once the gap closes enough for the fuel
and cladding to touch, and the gas's own temperature- and
composition-dependent conductivity (especially as fission gases mix with
the initial helium fill gas over a fuel rod's operating lifetime). This
simplification is explicit, not hidden, and is exactly the kind of
difference between a training exercise and a production fuel-performance
tool that is worth understanding directly.

Additionally, the `coord_type = RZ` syntax and the expectation that no
explicit boundary condition is needed at `r=0` (the axisymmetric weak
form's integration measure vanishes there automatically, imposing the
correct symmetry condition naturally) reflect general, long-established
axisymmetric finite-element practice, consistent with what a 2023 MOOSE
newsletter entry describing further ENHANCEMENTS to this coordinate
system implies about its having existed well before that -- but the
exact syntax was not independently re-confirmed via direct source
inspection the way some other objects in this project have been.

## What to do before fully trusting this exercise

Run `p04_start.i` as given. If the reported fuel centerline temperature
is in the range of roughly 1400-1500 K, and the temperature drop across
the gap is dramatically larger than the drop across the cladding (by a
factor of roughly 15-20x, not just modestly larger), the exercise is
behaving as intended. If temperatures come out negative, or if the
cladding (not the gap) shows the larger drop, suspect the per-block
material assignments first.
