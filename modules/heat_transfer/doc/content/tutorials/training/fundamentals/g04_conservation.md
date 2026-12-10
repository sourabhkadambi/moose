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

For a steady problem with a volumetric heat source, the heat generated inside
the domain must equal the heat leaving through the boundaries. A finite
element solution satisfies this balance exactly at ANY mesh resolution, but
only when the boundary heat flow is measured the way the method itself
defines it: from the residual at the boundary nodes. A boundary flux computed
from the temperature gradient does not balance exactly. It only approaches
the generated heat as the mesh is refined. This exercise measures both. It
reuses G2's sinusoidal-source problem (Substeps 1-2) and Step 3's
constant-source problem (Substep 3).

!listing modules/heat_transfer/tutorials/training/fundamentals/g04/g04_start.i caption=Starting input file for G4.

## How the boundary heat flow is measured

The input reports three quantities:

- `flux_left` and `flux_right` use `SideDiffusiveFluxIntegral`, which
  integrates `-k grad(T)` over the boundary using the temperature gradient in
  the boundary elements. This is the gradient-based flux.
- `residual_left` and `residual_right` are the residual-based heat flow. The
  two kernels add their residual to a tagged vector (`extra_vector_tags`),
  `TagVectorAux` copies that vector into the auxiliary variable
  `heat_residual`, and `NodalSum` adds its values over the boundary nodes. At
  a node with a fixed temperature, the residual of the kernels is the heat
  that the boundary condition must remove to hold that temperature. It is the
  thermal counterpart of a reaction force in a mechanics model. Its sign is
  negative for heat leaving the domain.
- `heat_generated` integrates the source function over the domain with
  `FunctionElementIntegral`.

The balance, and how it relates to the gradient-based flux, is described by
T. J. R. Hughes, G. Engel, L. Mazzei and M. G. Larson, "The continuous
Galerkin method is locally conservative", Journal of Computational Physics
163 (2000) 467-488.

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-g04 title='G4 progress' completion=heat-transfer-g04-complete next=index.html next_label='Return to the roadmap'

!training! substep id=g04-substep-1 title='Baseline conservation check' requires='heat-transfer-g04-substep01'

Run `g04_start.i` as given. Add `residual_left` and `residual_right`, and
compare the magnitude of the sum with `heat_generated`. Then add `flux_left`
and `flux_right` and compare again.

Upload the CSV file of this run.

!style! class=moose-training-hint

The residual-based values are negative, because heat leaves the domain at
both boundaries. Compare magnitudes.

!style-end!

!training csv-check id=heat-transfer-g04-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/g04/gold/g04_start_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Quantity | Value on the 20-element mesh |
| - | -: |
| `heat_generated` | 1256.6369 |
| `residual_left + residual_right` | -1256.6369 |
| `flux_left + flux_right` | 1251.4763 |

The residual-based sum matches the generated heat. The gradient-based sum is
0.4 percent low. `heat_generated` is itself evaluated with the element
quadrature rule: the exact integral of the source is 1256.6371.

!style-end!

!training-end!

!training! substep id=g04-substep-2 title='Double the source and confirm conservation still holds' requires='heat-transfer-g04-substep02'

Make a copy with the source function's amplitude doubled (`986960.4401`
becomes `1973920.8802`). The residual-based sum should double and still
match `heat_generated`.

Upload the CSV file of this run.

!style! class=moose-training-hint

Every term in this problem is proportional to the amplitude of the source.

!style-end!

!training csv-check id=heat-transfer-g04-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/g04/gold/g04_sin2_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Quantity | Value |
| - | -: |
| `heat_generated` | 2513.2738 |
| `residual_left + residual_right` | -2513.2738 |
| `flux_left + flux_right` | 2502.9525 |

!style-end!

!training-end!

!training! substep id=g04-substep-3 title='Confirm conservation for a completely different problem' requires='heat-transfer-g04-substep03'

Make a new copy, this time replacing the sinusoidal source with Step 3's
constant source: set the expression of `source_fn` to `800000`. The
residual-based balance should hold here too, for a completely different
source profile. Note what the gradient-based sum reports for this case.

Upload the CSV file of this run.

!style! class=moose-training-hint

For a constant source the generated heat is the source times the volume of
the bar, which is 0.1 long and 0.02 high.

!style-end!

!training csv-check id=heat-transfer-g04-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/g04/gold/g04_const_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Quantity | Value |
| - | -: |
| `heat_generated` | 1600.0000 |
| `residual_left + residual_right` | -1600.0000 |
| `flux_left + flux_right` | 1520.0000 |

The residual-based sum matches the generated heat on every mesh. The
gradient-based sum is 5 percent low on this mesh and only approaches the
generated heat as the mesh is refined: 1440 on 10 elements and 1520 on 20.
For the sinusoidal source it is 1236.08, 1251.48 and 1255.35 on 10, 20 and
40 elements.

!style-end!

!training-end!

!training! substep id=g04-substep-4 title='Reflect on what this check is, and is not, good for' requires='heat-transfer-g04-substep04'

This check would catch a broken source term or an incorrectly specified
boundary condition. If the two sides of the balance did not match, something
would be clearly wrong. It would NOT, by itself, tell you whether your
solution is accurate at any individual point: a mesh far too coarse to
resolve the true solution shape still conserves energy globally. Explain why
a conservation check and a pointwise accuracy check (like G1's or G3's) are
complementary, not substitutes for each other.

!style! class=moose-training-hint

Ask what each check can fail to notice.

!style-end!

!training placeholder-check id=heat-transfer-g04-substep04 question='Answer the reflection question above, then enter the development unlock code to continue.'

!style! class=moose-training-solution

A conservation check shows that the source, the boundary conditions and the
assembly are consistent with each other, on any mesh. It says nothing about
how well the temperature field is resolved. An accuracy check against a
reference shows how well the field is resolved, but only where it samples.
Each can pass while the other fails, so they test different things.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/g03_mms.md next=tutorials/training/fundamentals/index.md
