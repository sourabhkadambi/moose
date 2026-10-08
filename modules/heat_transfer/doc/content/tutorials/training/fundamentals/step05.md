# Step 5: Convection and Radiation

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- apply convective and radiative surface conditions;
- evaluate surface heat losses; and
- compare convection-dominated and radiation-dominated regimes.

## A note on this exercise's checks, and on object-name confidence

Despite radiation's genuinely nonlinear `T^4` dependence, this specific
problem reduces to a single nonlinear equation in one unknown (the
right-boundary surface temperature), because there is no volumetric
source and the left boundary is a plain fixed value — the same
"no-source interior is exactly linear" fact Step 2 relied on still
applies here. This substep's checks use real, numerically-solved expected
values (via root-finding on that one equation), not the development
unlock code — see `gold/PROVENANCE.md` for the full derivation. The
unlock code still works as a fallback on every check below, in case the
specific object names or sign conventions turn out to differ from what
was assumed.

The specific boundary-condition object names used below
(`ConvectiveHeatFluxBC` and, in later substeps, a radiative counterpart)
are this exercise's best-effort guess at the correct MOOSE class names,
with less confidence than Steps 2-3's `NeumannBC` and `BodyForce` (which
are long-established framework-level objects). If the build fails with an
"unknown object" or "unknown parameter" error on either of these, check
your installed MOOSE version's actual object name and parameter spelling
via `!syntax parameters` or the MOOSE source tree before assuming your own
input file is wrong.

## Starting input

The bar's left boundary is held at 500 K — hot enough that radiative
losses (which scale with the FOURTH power of absolute temperature) become
significant later in this exercise, not just a minor correction. The right
boundary has no condition yet.

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_start.i caption=Starting input file for Step 5.

## See parameters available for the required object

The missing object is a `ConvectiveHeatFluxBC` in the `[BCs]` system. If
this object name is wrong for your installed MOOSE version, the directive
below will fail with a clear error rather than silently showing nothing —
that failure itself is useful information about the correct name to use
instead.

!syntax parameters /BCs/ConvectiveHeatFluxBC heading='ConvectiveHeatFluxBC parameters' heading-level=3

## Guided exercise

!training sequence id=heat-transfer-step05 title='Step 5 progress' completion=heat-transfer-step05-complete next=step06.html next_label='Continue to Step 6'

!training! substep id=step05-substep-1 title='Add a convective boundary' requires='heat-transfer-step05-substep01'

Add a convective boundary condition at the right boundary, exchanging heat
with a 300 K environment at a heat-transfer coefficient of 50 W/m^2-K. Before
running, predict whether the resulting right-boundary surface temperature
will be closer to 300 K (the environment) or 500 K (the hot end) — think
about what a LARGE heat-transfer coefficient does to how effectively the
surface sheds heat to its surroundings.

!training check id=heat-transfer-step05-substep01 question='Enter the computed right-boundary surface temperature (in K).' answer=433.3333 tolerance=0.01 reveal=answer05.html

!training-end!

!training! substep id=step05-substep-2 title='Vary the heat-transfer coefficient' requires='heat-transfer-step05-substep02-low heat-transfer-step05-substep02-high'

Make two more copies: one with a much smaller heat-transfer coefficient
(try 10), and one with a much larger one (try 200). Compare the resulting
surface temperature AND the heat flux the surface sheds in each case —
these do not necessarily move in the same direction, since surface
temperature and heat-transfer coefficient both affect the heat-loss rate.

!training check id=heat-transfer-step05-substep02-low question='Enter the surface temperature (in K) for the weak-convection case (heat-transfer coefficient 10).' answer=481.8182 tolerance=0.01

!training check id=heat-transfer-step05-substep02-high question='Enter the surface temperature (in K) for the strong-convection case (heat-transfer coefficient 200).' answer=366.6667 tolerance=0.01

!training-end!

!training! substep id=step05-substep-3 title='Add radiation and compare regimes' requires='heat-transfer-step05-substep03'

Replace the convective boundary condition with a radiative one, exchanging
heat with the same 300 K environment at a representative surface emissivity
(try 0.8). Compare its surface temperature and heat loss against your
baseline convective case (Substep 1). Because this bar's hot end (500 K) is
well above typical "room-temperature" convection problems, radiation is
not a small correction here — compare the relative size of the two
mechanisms' heat losses, not just whether both are present.

!training check id=heat-transfer-step05-substep03 question='Enter the surface temperature (in K) for the radiative-only case.' answer=479.6617 tolerance=0.01

!training-end!

!training! substep id=step05-substep-4 title='Combined convection and radiation' requires='heat-transfer-step05-substep04'

Most real surfaces lose heat through both mechanisms simultaneously. Add
BOTH the convective (Substep 1 parameters) and radiative (Substep 3
parameters) boundary conditions to the same boundary at once, and record
the resulting full five-point temperature profile.

!training csv-check id=heat-transfer-step05-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step05/gold/step05_combined_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer05.html

!training-end!

!content pagination previous=tutorials/training/fundamentals/step04.md next=tutorials/training/fundamentals/step06.md
