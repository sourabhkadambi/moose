# G4: Global Energy Balance Verification

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- explain why global energy conservation is a structural property of a
  correctly-implemented finite element solve, not merely an accuracy
  target that improves with mesh refinement; and
- use a conservation check as an independent sanity check on a MOOSE
  model, separate from comparing point values to a reference solution.

## A note on this exercise's origin

This exercise replaces an earlier plan for G4 (a C++ kernel-development
exercise), dropped because this training does not include C++
development. This is not a smaller version of that original plan -- it
is a genuinely different verification technique, rounding out the
graduate track's coverage: G1 compares against an analytic solution, G2
observes a convergence rate, G3 manufactures an exact solution, and this
exercise checks a structural conservation property instead of accuracy
at all.

## The problem

For a steady problem with a volumetric heat source and no other way for
heat to leave the domain, the total heat generated inside must exactly
equal the net heat flux leaving through the boundaries -- true at ANY
mesh resolution, not just in the limit of a very fine mesh. This exercise
reuses G2's sinusoidal-source problem (Substeps 1-2) and Step 3's
original constant-source problem (Substep 3) to check this directly.

!listing modules/heat_transfer/tutorials/training/fundamentals/g04/g04_start.i caption=Starting input file for G4.

## A note on how the boundary flux is measured, and a finding worth knowing

This exercise uses `SideDiffusiveFluxIntegral`, confirmed via MOOSE's own
source code and a real example from an official MOOSE tutorial (see
`gold/PROVENANCE.md`), to measure the flux leaving each boundary. An
earlier attempt to verify this exercise's own reference values with a
naive finite-difference gradient estimate did NOT show exact conservation
-- only the mathematically consistent flux measurement MOOSE's own
postprocessor is understood to provide does. See `gold/PROVENANCE.md` for
the full story -- a useful reminder that "measuring a quantity correctly"
is itself part of doing verification correctly, not a minor technical
detail.

## Guided exercise

!training sequence id=heat-transfer-g04 title='G4 progress' completion=heat-transfer-g04-complete next=tutorials/training/fundamentals/index.html next_label='Return to the roadmap'

!training! substep id=g04-substep-1 title='Baseline conservation check' requires='heat-transfer-g04-substep01'

Run `g04_start.i` as given. Add together `flux_left` and `flux_right`,
and enter their sum.

!training check id=heat-transfer-g04-substep01 question='Enter the sum of flux_left and flux_right.' answer=1256.637061 tolerance=0.01 reveal=g04_conservation_answer.html

!training-end!

!training! substep id=g04-substep-2 title='Double the source and confirm conservation still holds' requires='heat-transfer-g04-substep02'

Make a copy with the source function's amplitude doubled (change `100`
to `200` inside the `sin(...)` expression's leading coefficient, i.e.
`986960.4401` becomes `1973920.8802`). Conservation should still hold
exactly -- the total flux out should also double.

!training check id=heat-transfer-g04-substep02 question='Enter the sum of flux_left and flux_right for the doubled-amplitude case.' answer=2513.274122 tolerance=0.02

!training-end!

!training! substep id=g04-substep-3 title='Confirm conservation for a completely different problem' requires='heat-transfer-g04-substep03'

Make a new copy, this time replacing the sinusoidal source with Step 3's
original constant source (replace the `[Functions]` block and the
`source` kernel's `function = source_fn` with a plain `BodyForce` using
`value = 800000` directly, the same way Step 3 itself was built).
Conservation should hold here too, for a completely different source
profile.

!training check id=heat-transfer-g04-substep03 question='Enter the sum of flux_left and flux_right for the constant-source case.' answer=1600.0 tolerance=0.01

!training-end!

!training! substep id=g04-substep-4 title='Reflect on what this check is, and is not, good for' requires='heat-transfer-g04-substep04'

This check would catch a genuinely broken source term or an incorrectly
specified boundary condition -- if the two sides of this balance did not
match, something would be clearly wrong. It would NOT, by itself, tell
you whether your solution is accurate at any individual point: a mesh far
too coarse to resolve the true solution shape could, in principle, still
conserve energy globally while being quite wrong pointwise. Explain why a
conservation check and a pointwise accuracy check (like G1's or G3's) are
complementary, not substitutes for each other.

!training placeholder-check id=heat-transfer-g04-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!training-end!

!content pagination previous=tutorials/training/fundamentals/g03_mms.md next=tutorials/training/fundamentals/index.md
