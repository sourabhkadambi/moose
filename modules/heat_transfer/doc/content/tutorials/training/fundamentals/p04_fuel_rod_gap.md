# P4: Fuel Pellet-Gap-Cladding Heat Transfer

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- set up an axisymmetric (cylindrical) multi-region conduction problem
  with a volumetric heat source in only one region;
- explain why a thin, low-conductivity gas gap can dominate a fuel rod's
  total thermal resistance far more than a much thicker solid cladding
  layer; and
- identify what this simplified model leaves out compared to a full
  fuel-performance treatment of the fuel-cladding gap.

## A note on this exercise's physics and its simplifications

This exercise models the gap between fuel and cladding as a thin, solid,
conducting annulus using helium's own thermal conductivity -- a
reasonable first approximation of gas-gap conduction, but NOT the full
gap heat transfer treatment a real fuel-performance code (like BISON,
which this training is ultimately built around) would use. Real gap
models also account for radiative heat transfer across the gap,
contact conductance once the gap closes enough for surfaces to touch,
and the gas's own evolving composition and conductivity as fission gases
mix with the initial helium fill gas over a fuel rod's operating
lifetime. This simplification is explicit, not hidden -- see
`gold/PROVENANCE.md` for the full discussion.

This is also the first exercise in this module using axisymmetric
(`coord_type = RZ`) geometry, and the `coord_type` syntax itself was not
independently re-confirmed via direct source inspection the way some
other objects in this project have been (though RZ axisymmetric
coordinates are a long-established, basic MOOSE capability).

## The problem

A representative (rounded for pedagogical cleanliness, not modeling any
specific real fuel design) PWR-like fuel rod cross-section: a UO2 fuel
pellet (4.1 mm radius) generating heat uniformly throughout its volume,
surrounded by a thin helium-filled gap (0.1 mm), surrounded by Zircaloy
cladding (0.6 mm thick), with the cladding's outer surface held at a
fixed 600 K (representing the coolant side, simplified the same way
Steps 1-3 started with fixed boundaries before Step 5 introduced
convection).

!listing modules/heat_transfer/tutorials/training/fundamentals/p04/p04_start.i caption=Starting input file for P4.

Three radial regions, each its own mesh block (the same
`SubdomainBoundingBoxGenerator` technique P1 introduced), each with its
own `HeatConductionMaterial`, and a volumetric `BodyForce` restricted to
the fuel block only, representing uniform fission heating.

## Guided exercise

!training sequence id=heat-transfer-p04 title='P4 progress' completion=heat-transfer-p04-complete next=p05_qa_vv.html next_label='Continue to P5'

!training! substep id=p04-substep-1 title='Baseline: full radial temperature profile' requires='heat-transfer-p04-substep01'

Run `p04_start.i` as given. Record the fuel centerline temperature, and
compare the temperature drop across the gap to the temperature drop
across the cladding.

!training csv-check id=heat-transfer-p04-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p04/gold/p04_solution_out.csv absolute_tolerance=0.5 relative_tolerance=1e-6 reveal=p04_fuel_rod_gap_answer.html

!training-end!

!training! substep id=p04-substep-2 title='Gap closure' requires='heat-transfer-p04-substep02'

Real fuel rods experience gap closure over their operating lifetime, as
the fuel pellet swells and the cladding creeps inward. Make a copy with
the gap thickness reduced from 0.1 mm to 0.05 mm (move the gap/cladding
interface from 0.0042 to 0.00415, keeping the cladding's own thickness
the same by also moving the outer radius to 0.00475). Record the new
fuel centerline temperature.

!training check id=heat-transfer-p04-substep02 question='Enter the new fuel centerline temperature, in K, after gap closure.' answer=1245.0538 tolerance=0.5

!training-end!

!training! substep id=p04-substep-3 title='Increased power' requires='heat-transfer-p04-substep03'

Make a copy of the original (unclosed) gap case with the volumetric heat
generation increased from 3.0e8 to 4.0e8 W per cubic meter. Record the
new fuel centerline temperature.

!training check id=heat-transfer-p04-substep03 question='Enter the new fuel centerline temperature, in K, at the higher power.' answer=1728.4981 tolerance=0.5

!training-end!

!training! substep id=p04-substep-4 title='Reflect on the gaps outsized importance' requires='heat-transfer-p04-substep04'

Despite being roughly six times thinner than the cladding, the gap
contributes roughly twenty times more thermal resistance. Explain, using
the thermal-resistance formula for cylindrical layers, why a material's
thickness alone does not determine its contribution to total thermal
resistance -- and why this specific fact is a major reason fuel
performance codes invest heavily in accurately modeling gap conductance
and its evolution over a fuel rod's lifetime.

!training placeholder-check id=heat-transfer-p04-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/p03_convection_radiation.md next=tutorials/training/fundamentals/p05_qa_vv.md
