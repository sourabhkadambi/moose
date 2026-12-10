# P1: Composite Multilayer Wall

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- set up a multi-material mesh using block-restricted mesh generators
  and materials;
- apply the classical thermal-resistance-in-series formula to a
  real-world multilayer wall problem; and
- explain, quantitatively, why insulation dominates a composite wall's
  thermal performance far more than a structurally important but
  thermally conductive layer like steel.

## The problem

A composite wall, 0.1 m thick overall, built from three layers in
series: insulation (0.02 m, very low conductivity), concrete (0.06 m,
moderate conductivity), and a thin steel plate (0.02 m, very high
conductivity). The outside is held at 300 K, the inside at 280 K.

!listing modules/heat_transfer/tutorials/training/fundamentals/p01/p01_start.i caption=Starting input file for P1.

This is the first exercise in this module requiring a multi-material
mesh. `SubdomainBoundingBoxGenerator` carves the single generated mesh
into three named blocks, one per layer, and each
`HeatConductionMaterial` is restricted to its own block via `block =`.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-p01 title='P1 progress' completion=heat-transfer-p01-complete next=p02_nafems_t3.html next_label='Continue to P2'

!training! substep id=p01-substep-1 title='Baseline: three layers in series' requires='heat-transfer-p01-substep01'

Run `p01_start.i` as given and record the full profile: the two boundary
values and both interface temperatures.

Upload the CSV file of this run.

!style! class=moose-training-hint

The temperature drop across each layer is proportional to that layer's
thermal resistance, its thickness divided by its conductivity.

!style-end!

!training csv-check id=heat-transfer-p01-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p01/gold/p01_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Position | Temperature (K) |
| - | -: |
| x = 0.00 | 300.0000 |
| x = 0.02 | 282.6238 |
| x = 0.08 | 280.0174 |
| x = 0.10 | 280.0000 |

Almost all of the 20 K drop is across the insulation.

!style-end!

!training-end!

!training! substep id=p01-substep-2 title='Improve the insulation' requires='heat-transfer-p01-substep02'

Make a copy with the insulation layer's conductivity reduced from 0.05 to
0.02 W/m-K, a better insulating material. Before running, predict whether the
heat flux through the wall will increase or decrease, and which way the
temperature at the insulation-concrete interface (x = 0.02) will move.

Upload the CSV file of this run.

!style! class=moose-training-hint

A lower conductivity gives that layer more resistance. Less heat then flows
through the whole wall, so less temperature is left to drop across the other
two layers.

!style-end!

!training csv-check id=heat-transfer-p01-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/p01/gold/p01_k002_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The temperature at the insulation-concrete interface moves from 282.6238 K to
281.1392 K, closer to the 280 K side, and the heat flux falls from 43.44 to
18.86 W/m^2.

!style-end!

!training-end!

!training! substep id=p01-substep-3 title='Compute the total heat flux' requires='heat-transfer-p01-substep03'

Using the baseline case, compute the heat flux through the wall by hand
with the series-resistance formula,
`q = (T_left - T_right) / (R1 + R2 + R3)`. Which single layer contributes the
most resistance, and by how much compared with the other two combined?

!style! class=moose-training-hint

Each layer's resistance is its thickness divided by its conductivity, and
the three resistances add.

!style-end!

!training check id=heat-transfer-p01-substep03 question='Enter the computed heat flux, in W per square meter.' answer=43.440487 tolerance=0.01

!style! class=moose-training-solution

The resistances are 0.02/0.05 = 0.4 for the insulation, 0.06/1.0 = 0.06 for
the concrete and 0.02/50 = 0.0004 for the steel, a total of 0.4604. The heat
flux is 20/0.4604 = 43.4405 W/m^2. The insulation provides about 87 percent
of the resistance.

!style-end!

!training-end!

!training! substep id=p01-substep-4 title='Reflect on engineering implications' requires='heat-transfer-p01-substep04'

The steel layer conducts heat a thousand times more easily than the
insulation layer, per unit length, yet contributes a negligible fraction
of the wall's total thermal resistance. Explain why a structural
engineer choosing a stronger, more conductive material for a wall's
structural layer does not meaningfully compromise the wall's thermal
performance, provided the insulation layer is sized appropriately.

!style! class=moose-training-hint

Compare the three resistances from Substep 3.

!style-end!

!training placeholder-check id=heat-transfer-p01-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

Resistance is thickness divided by conductivity. The steel's resistance,
0.0004, is a thousandth of the insulation's 0.4, so changing the structural
material changes the total by a fraction of a percent. The insulation sets
the heat flow.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/index.md next=tutorials/training/fundamentals/p02_nafems_t3.md
