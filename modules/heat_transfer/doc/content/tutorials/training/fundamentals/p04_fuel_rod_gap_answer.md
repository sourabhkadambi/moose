# P4: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/p04_fuel_rod_gap.md).

## Hint 1: Why the fuel region has a parabolic profile

With a uniform volumetric heat source and zero heat flux at the
centerline (by symmetry), integrating the governing equation twice gives

```
T(r) = T_fuel_surface + q'''/(4*k_fuel) * (r_fuel^2 - r^2)
```

This is a classical result in nuclear fuel performance -- the parabolic
shape (not linear, unlike the no-source gap and cladding regions) is why
the centerline is always the hottest point in a uniformly-heated fuel
pellet.

## Hint 2: Why cylindrical layers use a logarithmic, not linear, resistance formula

Unlike P1's planar composite wall (`R = L/k`), a cylindrical layer's
resistance is `R = ln(r_outer/r_inner) / (2*pi*k)` per unit length --
this comes directly from solving the radial conduction equation in
cylindrical coordinates with no source. This is why the thin gap, in
relative terms, contributes so much more resistance than its physical
thickness alone would suggest: the formula depends on the RATIO of the
radii, not their difference.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/p04/p04_start.i caption=P4 starting input file.

| Location | Temperature (K) |
| - | -: |
| Fuel centerline | 1446.3736 |
| Fuel surface | 1028.1711 |
| Gap, near cladding side | 661.1152 |
| Cladding outer (boundary) | 600.0000 |

Gap closure (0.05 mm instead of 0.1 mm): centerline drops to 1245.0538 K
-- over 200 K lower, from halving just one 0.1 mm-thick layer.

Higher power (4.0e8 instead of 3.0e8 W/m^3): centerline rises to
1728.4981 K.

See `gold/PROVENANCE.md` for the full derivation, including a real
mistake caught during this exercise's own development (an initial sample
point for the gap postprocessor was accidentally placed just outside the
gap's actual bounds, in the cladding instead, giving a physically
impossible result that was caught by basic sanity-checking) and a
detailed discussion of what this simplified gap model leaves out
compared to a full fuel-performance treatment.

!content pagination previous=tutorials/training/fundamentals/p04_fuel_rod_gap.md next=tutorials/training/fundamentals/p05_qa_vv.md
