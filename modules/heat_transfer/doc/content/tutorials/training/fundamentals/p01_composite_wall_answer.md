# P1: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/p01_composite_wall.md).

## Hint 1: The resistances-in-series formula

For layers in perfect thermal contact with no internal heat source, the
heat flux `q` is the same constant value through every layer (steady-state
conservation). Each layer's own resistance is `R_i = L_i / k_i`, and:

```
q = (T_left - T_right) / (R1 + R2 + R3)
```

Each interface temperature follows by stepping through the layers:
`T_next = T_prev - q*R_i`.

## Hint 2: MOOSE system

Three `SubdomainBoundingBoxGenerator` mesh generators, chained together
(each one's `input` is the previous one's name), carve the single
generated mesh into three named blocks. Each `HeatConductionMaterial`
is then restricted to its own block using `block = <name>`.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/p01/p01_start.i caption=P1 starting input file.

| Position | Temperature (K) |
| - | -: |
| x=0.00 | 300.000000 |
| x=0.02 | 282.623805 |
| x=0.08 | 280.017376 |
| x=0.10 | 280.000000 |

Heat flux: 43.440487 W/m^2.

Degraded-insulation case (k=0.02 instead of 0.05): heat flux drops to
18.860807 W/m^2, and the x=0.02 interface temperature rises to
281.139193 K -- both consistent with worse insulation meaning more
resistance, less heat flow, and a smaller temperature drop across the
remaining two layers.

See `gold/PROVENANCE.md` for the full derivation.

!content pagination previous=tutorials/training/fundamentals/p01_composite_wall.md next=tutorials/training/fundamentals/p02_nafems_t3.md
