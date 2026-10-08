# Provenance of P1's gold values

**These values come from the classical thermal-resistance-in-series
formula, an exact analytic result for this problem class, not from
running MOOSE.**

## Why this problem has an exact solution

For steady, source-free 1D conduction through multiple layers in
perfect thermal contact, each layer individually satisfies `T''=0`
(exactly representable by linear finite elements, the same fact Steps
1-3 relied on), and the heat flux `q` is the SAME constant value
throughout every layer (steady-state conservation, no source anywhere).
This is the classical "resistances in series" circuit analogy: each
layer contributes a thermal resistance `R_i = L_i / k_i` (per unit
area), and

```
q = (T_left - T_right) / (R_1 + R_2 + R_3)
```

Each interface temperature follows from `T_next = T_prev - q*R_i`,
applied layer by layer.

## This problem's specific values

Three layers, left to right: insulation (`L=0.02 m`, `k=0.05 W/m-K`),
concrete (`L=0.06 m`, `k=1.0 W/m-K`), steel (`L=0.02 m`, `k=50 W/m-K`).
Boundary temperatures: `T(0)=300 K`, `T(0.1)=280 K`.

```
R1 = 0.02/0.05 = 0.4
R2 = 0.06/1.0  = 0.06
R3 = 0.02/50   = 0.0004
R_total = 0.4604 (m^2-K/W)
q = (300-280)/0.4604 = 43.440487 W/m^2
```

| Position | Temperature (K) |
| - | -: |
| x=0.00 (left boundary) | 300.000000 |
| x=0.02 (insulation/concrete interface) | 282.623805 |
| x=0.08 (concrete/steel interface) | 280.017376 |
| x=0.10 (right boundary) | 280.000000 |

Note how little of the 20 K total drop occurs across the steel layer
(0.017 K) compared to the insulation layer (17.4 K) -- a direct,
intuitive illustration of why insulation, not steel, dominates a wall's
thermal resistance, despite steel conducting a thousand times better per
unit length.

## MOOSE implementation: multi-block mesh and materials

This is the first exercise in this module to require a multi-material
mesh. The approach (three `SubdomainBoundingBoxGenerator` mesh
generators, chained together, each carving out one layer's region into
its own named block, followed by three `HeatConductionMaterial` objects
each restricted to one block via `block = <name>`) was confirmed via a
real, official MOOSE tutorial example using this exact pattern
(`modules/solid_mechanics/tutorials/introduction/step03.html`, "Step 3 -
Subdomains and subdomain-specific properties") -- not assumed from
documentation alone.

## What this does NOT cover

This confirms the resistances-in-series mathematics, which is
well-established and not specific to MOOSE. It does not confirm that
`SubdomainBoundingBoxGenerator`'s exact bounding-box coordinate
convention (whether boundaries are treated as inclusive or exclusive at
shared faces between adjacent boxes) behaves exactly as assumed for
elements that happen to sit precisely on a layer boundary -- though
since the mesh uses `nx=40` elements (giving element boundaries at every
0.0025 m, which evenly divides into 0.02 and 0.08), no element should
actually straddle a layer interface.

## What to do before fully trusting this exercise

Run `p01_start.i` as given and compare the four reported temperatures
against the table above. If the interface temperatures look wrong but
the boundary values (300 and 280) are correct, check whether the
`block_name`s were correctly referenced in the `[Materials]` block.
