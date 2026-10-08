# P3: Convection and Radiation Benchmark

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- quantify how much of a surface's total heat loss comes from radiation
  versus convection, at a given temperature; and
- explain, with real numbers, why radiation becomes increasingly
  important relative to convection as temperature rises.

## A note on this exercise's values and object names

This exercise reuses Step 5's exact method (reducing the nonlinear
boundary energy balance to a single solvable equation) and carries the
exact same object-name uncertainty Step 5 already documented --
`ConvectiveHeatFluxBC` and this exercise's radiative boundary condition
are this project's best-effort guess at the correct MOOSE object names,
not independently confirmed. See `gold/PROVENANCE.md` for the full
derivation.

## The problem

This exercise asks Step 5's same question at a much higher temperature:
a bar held at 800 K on one end (rather than Step 5's 500 K), losing heat
through BOTH convection and radiation at the other end. At this higher
temperature, radiation's `T^4` scaling makes it contribute roughly HALF
of the total heat loss -- a much larger share than at Step 5's more
moderate temperature, and directly relevant to the kind of elevated
temperatures found in nuclear fuel performance applications.

!listing modules/heat_transfer/tutorials/training/fundamentals/p03/p03_start.i caption=Starting input file for P3.

## Guided exercise

!training sequence id=heat-transfer-p03 title='P3 progress' completion=heat-transfer-p03-complete next=p04_fuel_rod_gap.html next_label='Continue to P4'

!training! substep id=p03-substep-1 title='Baseline: combined losses at 800 K' requires='heat-transfer-p03-substep01'

Run `p03_start.i` as given. Record the surface temperature and the
convective and radiative heat fluxes separately.

!training check id=heat-transfer-p03-substep01 question='Enter the computed surface temperature, in K.' answer=651.5873 tolerance=0.01 reveal=p03_convection_radiation_answer.html

!training-end!

!training! substep id=p03-substep-2 title='Compare radiations share at two different temperatures' requires='heat-transfer-p03-substep02'

Using Step 5's own 500 K result and this exercise's 800 K result,
compute what fraction of total heat loss radiation contributes at each
temperature. Confirm radiation's share is noticeably larger at 800 K.

!training placeholder-check id=heat-transfer-p03-substep02 question='Compute radiations fractional share of total heat loss at both temperatures and confirm it increases at the higher one, then enter the development unlock code to continue.'

!training-end!

!training! substep id=p03-substep-3 title='Vary emissivity' requires='heat-transfer-p03-substep03-low heat-transfer-p03-substep03-high'

Make two copies, one with emissivity reduced to 0.3 (a polished or
reflective surface) and one with it increased to 0.9 (a rough, highly
radiating surface). Record the surface temperature for each.

!training check id=heat-transfer-p03-substep03-low question='Enter the surface temperature, in K, for the low-emissivity case.' answer=686.3557 tolerance=0.01

!training check id=heat-transfer-p03-substep03-high question='Enter the surface temperature, in K, for the high-emissivity case.' answer=646.0330 tolerance=0.01

!training-end!

!training! substep id=p03-substep-4 title='Full profile' requires='heat-transfer-p03-substep04'

Using the baseline (Substep 1) case, record the full five-point
temperature profile.

!training csv-check id=heat-transfer-p03-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/p03/gold/p03_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!training-end!

!content pagination previous=tutorials/training/fundamentals/p02_nafems_t3.md next=tutorials/training/fundamentals/p04_fuel_rod_gap.md
