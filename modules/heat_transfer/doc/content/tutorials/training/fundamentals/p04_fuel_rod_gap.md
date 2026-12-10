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

This is also the first exercise in this module using axisymmetric geometry,
set with `coord_type = RZ` in the `[Mesh]` block. The x coordinate is then
the radius.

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

Three radial regions, each its own mesh block, each with its own
`HeatConductionMaterial`, and a volumetric `BodyForce` restricted to the fuel
block only, representing uniform fission heating. `CartesianMeshGenerator`
builds the three regions from their radial widths (`dx`), so that the two
interfaces fall exactly on element edges. `RenameBlockGenerator` names the
blocks, and `SideSetsBetweenSubdomainsGenerator` adds a named surface at each
interface. The fuel-surface and cladding-inner temperatures are reported as
averages over those surfaces with `SideAverageValue`.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-p04 title='P4 progress' completion=heat-transfer-p04-complete next=index.html next_label='Return to the roadmap'

!training! substep id=p04-substep-1 title='Baseline: full radial temperature profile' requires='heat-transfer-p04-substep01'

Run `p04_start.i` as given. Record the fuel centerline temperature, and
compare the temperature drop across the gap to the temperature drop
across the cladding.

Upload the CSV file of this run.

!style! class=moose-training-hint

The input runs as given. The drop across the gap is `T_fuel_surface` minus
`T_clad_inner`, and the drop across the cladding is `T_clad_inner` minus
`T_clad_outer`.

!style-end!

!training csv-check id=heat-transfer-p04-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/p04/gold/p04_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Location | Temperature (K) |
| - | -: |
| Fuel centerline | 1446.3849 |
| Fuel surface | 1026.1227 |
| Cladding inner surface | 621.0437 |
| Cladding outer (boundary) | 600.0000 |

The drop across the gap is 405.1 K, against 21.0 K across the cladding. In
the fuel the profile is parabolic, because the heat is generated there. In
the gap and the cladding, which have no source, the resistance of a
cylindrical layer per unit length is `ln(r_outer/r_inner) / (2*pi*k)`.

These values are MOOSE output. The analytic centerline temperature is
1446.3736 K. The difference is discretization error.

!style-end!

!training-end!

!training! substep id=p04-substep-2 title='Gap closure' requires='heat-transfer-p04-substep02'

Real fuel rods experience gap closure over their operating lifetime, as
the fuel pellet swells and the cladding creeps inward. Make a copy with
the gap thickness reduced from 0.1 mm to 0.05 mm: change the middle entry
of `dx` in the mesh generator from 0.0001 to 0.00005. The cladding keeps its
thickness and moves inward with the gap.

Upload the CSV file of this run.

!style! class=moose-training-hint

Only the middle entry of `dx` changes. The block names, the interface
surfaces and the postprocessors follow the mesh.

!style-end!

!training csv-check id=heat-transfer-p04-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/p04/gold/p04_gap50_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The centerline drops to 1245.3030 K, about 200 K lower, from halving one
layer that is 0.1 mm thick. The analytic value is 1245.0538 K.

!style-end!

!training-end!

!training! substep id=p04-substep-3 title='Increased power' requires='heat-transfer-p04-substep03'

Make a copy of the original gap case with the volumetric heat generation
increased from 3.0e8 to 4.0e8 W per cubic meter.

Upload the CSV file of this run.

!style! class=moose-training-hint

With fixed conductivities, every temperature rise above the 600 K boundary
is proportional to the power.

!style-end!

!training csv-check id=heat-transfer-p04-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/p04/gold/p04_q4e8_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

The centerline rises to 1728.5132 K. The analytic value is 1728.4981 K.

!style-end!

!training-end!

!training! substep id=p04-substep-4 title='Reflect on the gaps outsized importance' requires='heat-transfer-p04-substep04'

Despite being roughly six times thinner than the cladding, the gap
contributes roughly twenty times more thermal resistance. Explain, using
the thermal-resistance formula for cylindrical layers, why a material's
thickness alone does not determine its contribution to total thermal
resistance, and why this is a major reason fuel performance codes invest
heavily in modeling gap conductance and its evolution over a fuel rod's
lifetime.

!style! class=moose-training-hint

Compare the conductivities of the gap and the cladding as well as their
thicknesses.

!style-end!

!training placeholder-check id=heat-transfer-p04-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

For a cylindrical layer the resistance per unit length is
`ln(r_outer/r_inner) / (2*pi*k)`. The gap is about six times thinner than
the cladding, but its conductivity is about a hundred times lower (0.15
against 16), so its resistance is about 19 times larger. The gap therefore
controls the fuel temperature, and its conductance changes over the life of
the rod as the gap closes and the gas composition changes.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/p03_convection_radiation.md next=tutorials/training/fundamentals/p05_qa_vv.md
