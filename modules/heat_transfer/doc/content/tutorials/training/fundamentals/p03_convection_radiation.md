# P3: Convection and Radiation Benchmark

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- quantify how much of a surface's total heat loss comes from radiation
  versus convection, at a given temperature; and
- explain, with real numbers, why radiation becomes increasingly
  important relative to convection as temperature rises.

## A note on this exercise's values

This exercise reuses Step 5's method, reducing the nonlinear boundary energy
balance to a single equation. MOOSE output for the starting input agrees with
the values found that way. The equation is the surface energy balance given
in Step 5, with the hot boundary at 800 K.

## The problem

This exercise asks Step 5's same question at a much higher temperature:
a bar held at 800 K on one end (rather than Step 5's 500 K), losing heat
through BOTH convection and radiation at the other end. At this higher
temperature, radiation's `T^4` scaling makes it contribute roughly HALF
of the total heat loss -- a larger share than at 500 K, and directly
relevant to the kind of elevated
temperatures found in nuclear fuel performance applications.

!listing modules/heat_transfer/tutorials/training/fundamentals/p03/p03_start.i caption=Starting input file for P3.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-p03 title='P3 progress' completion=heat-transfer-p03-complete next=p04_fuel_rod_gap.html next_label='Continue to P4'

!training! substep id=p03-substep-1 title='Baseline: combined losses at 800 K' requires='heat-transfer-p03-substep01'

Run `p03_start.i` as given. Record the surface temperature, `T_x100`, and the
rest of the profile.

Upload the CSV file of this run.

!style! class=moose-training-hint

The input runs as given. The surface that loses heat is the right boundary.

!style-end!

!training csv-check id=heat-transfer-p03-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p03/gold/p03_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The profile is 800, 762.8968, 725.7936, 688.6905, 651.5873. The surface is at
651.5873 K.

!style-end!

!training-end!

!training! substep id=p03-substep-2 title='Run the same input at 500 K' requires='heat-transfer-p03-substep02'

Make a copy of this exercise's input with the hot end at 500 K, so that
only the temperature differs between the two runs. You will compare the two
runs in Substep 4.

Upload the CSV file of the 500 K run.

!style! class=moose-training-hint

Only the `value` of the `hot_end` boundary condition changes.

!style-end!

!training csv-check id=heat-transfer-p03-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/p03/gold/p03_hot500_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

With the hot end at 500 K the surface is at 453.7098 K.

!style-end!

!training-end!

!training! substep id=p03-substep-3 title='Vary emissivity' requires='heat-transfer-p03-substep03'

Return to the 800 K hot end and make two copies, one with
`emissivity_function` reduced to 0.3 (a polished or reflective surface) and
one with it increased to 0.9 (a rough, highly radiating surface). Record the
surface temperature for each.

Upload the CSV file of the case with an emissivity of 0.9.

!style! class=moose-training-hint

A higher emissivity sheds more heat by radiation, so the surface runs cooler.

!style-end!

!training csv-check id=heat-transfer-p03-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/p03/gold/p03_e09_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Emissivity | Surface temperature |
| -: | -: |
| 0.3 | 686.3557 |
| 0.8 (baseline) | 651.5873 |
| 0.9 | 646.0330 |

!style-end!

!training-end!

!training! substep id=p03-substep-4 title='Radiations share of the heat loss' requires='heat-transfer-p03-substep04'

For the 800 K baseline and for the 500 K run, compute what fraction of the
total heat loss is radiation. The total heat loss per unit area equals the
heat conducted to the surface, `k * (T_hot - T_surface) / L`. The convective
part is `h * (T_surface - 300)`, and radiation is the rest.

Enter the fraction for the 800 K baseline.

!style! class=moose-training-hint

In this input `k` is 10, `L` is 0.1 and `h` is 20. Use the surface
temperatures from Substeps 1 and 2.

!style-end!

!training check id=heat-transfer-p03-substep04 question='Enter radiations share of the total heat loss for the 800 K baseline, as a fraction between 0 and 1.' answer=0.526 tolerance=0.005

!style! class=moose-training-solution

| Hot end | Surface temperature | Total loss (W/m^2) | Convection | Radiation | Radiation share |
| -: | -: | -: | -: | -: | -: |
| 500 K | 453.7098 | 4629.0 | 3074.2 | 1554.8 | 0.336 |
| 800 K | 651.5873 | 14841.3 | 7031.7 | 7809.5 | 0.526 |

Convection grows in proportion to the temperature difference, while
radiation grows with the fourth power of the absolute temperature, so its
share rises with temperature.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/p02_nafems_t3.md next=tutorials/training/fundamentals/p04_fuel_rod_gap.md
