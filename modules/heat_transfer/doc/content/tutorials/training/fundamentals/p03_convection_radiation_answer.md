# P3: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/p03_convection_radiation.md).

## Hint 1: Why radiation's share grows with temperature

Convective flux scales linearly with the temperature difference
(`h*(Ts-T_inf)`), while radiative flux scales with the FOURTH power of
absolute temperature (`eps*sigma*(Ts^4-T_surr^4)`). As the hot-end
temperature rises, the radiative term grows much faster than the
convective term, so its share of the total steadily increases -- exactly
what this exercise's comparison between 500 K (Step 5) and 800 K (this
exercise) is meant to demonstrate quantitatively.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/p03/p03_start.i caption=P3 starting input file.

| Case | Surface T (K) | Radiation's share of total loss |
| - | -: | -: |
| 500 K hot end (Step 5-style) | 453.7098 | 33.6% |
| 800 K hot end (this exercise, baseline) | 651.5873 | 52.6% |
| 800 K, eps=0.3 | 686.3557 | - |
| 800 K, eps=0.9 | 646.0330 | - |

Full profile (baseline case): 800.0000, 762.8968, 725.7936, 688.6905,
651.5873.

See `gold/PROVENANCE.md` for the full derivation, and Step 5's own
`gold/PROVENANCE.md` for the shared object-name uncertainty both
exercises carry.

!content pagination previous=tutorials/training/fundamentals/p03_convection_radiation.md next=tutorials/training/fundamentals/p04_fuel_rod_gap.md
