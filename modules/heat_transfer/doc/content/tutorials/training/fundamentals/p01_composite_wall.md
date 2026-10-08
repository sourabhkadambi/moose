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

!training sequence id=heat-transfer-p01 title='P1 progress' completion=heat-transfer-p01-complete next=p02_nafems_t3.html next_label='Continue to P2'

!training! substep id=p01-substep-1 title='Baseline: three layers in series' requires='heat-transfer-p01-substep01'

Run `p01_start.i` as given and record the full profile (boundary values
plus both interface temperatures).

!training csv-check id=heat-transfer-p01-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p01/gold/p01_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=p01_composite_wall_answer.html

!training-end!

!training! substep id=p01-substep-2 title='Degrade the insulation' requires='heat-transfer-p01-substep02'

Make a copy with the insulation layer's conductivity reduced from 0.05 to
0.02 W/m-K (representing degraded or wet insulation). Before running,
predict whether the heat flux through the wall will increase or
decrease. Record the new interface temperature at x=0.02.

!training check id=heat-transfer-p01-substep02 question='Enter the new interface temperature, in K, at the insulation-concrete interface.' answer=281.139193 tolerance=0.01

!training-end!

!training! substep id=p01-substep-3 title='Compute the total heat flux' requires='heat-transfer-p01-substep03'

Using the baseline case's results, compute the heat flux through the
wall by hand using the series-resistance formula
(`q = (T_left - T_right) / (R1 + R2 + R3)`), and compare it to your
intuition: which single layer contributes the most resistance, and by
how much, compared to the other two combined?

!training check id=heat-transfer-p01-substep03 question='Enter the computed heat flux, in W per square meter.' answer=43.440487 tolerance=0.01

!training-end!

!training! substep id=p01-substep-4 title='Reflect on engineering implications' requires='heat-transfer-p01-substep04'

The steel layer conducts heat a thousand times more easily than the
insulation layer, per unit length, yet contributes a negligible fraction
of the wall's total thermal resistance. Explain why a structural
engineer choosing a stronger, more conductive material for a wall's
structural layer does not meaningfully compromise the wall's thermal
performance, provided the insulation layer is sized appropriately.

!training placeholder-check id=heat-transfer-p01-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/index.md next=tutorials/training/fundamentals/p02_nafems_t3.md
