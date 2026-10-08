# Provenance of G4's reference values

**These values come from an independently-implemented finite-element
solver's exact weak-form reaction calculation, not from running MOOSE.**
This exercise replaces the original graduate-track G4 (a C++ kernel
development exercise), which was dropped per direct instruction that
this training should not include C++ development -- this is a
genuinely different verification TECHNIQUE from G1-G3, not a smaller
version of the original plan.

## What this exercise verifies, and why it is different from G1-G3

G1 compares against an analytic solution. G2 observes a convergence
RATE. G3 manufactures an exact solution and its matching source term.
All three are about ACCURACY -- how close a numerical result is to a
known correct answer, which generally depends on mesh resolution.

This exercise checks something structurally different: global energy
conservation, a property that correctly-implemented finite element
methods satisfy EXACTLY, at ANY mesh resolution -- not something that
merely improves as the mesh is refined. For a steady problem with a
volumetric heat source and no other heat loss mechanism, the total heat
generated inside the domain must exactly equal the net heat flux leaving
through its boundaries. If it does not, in a converged solve, something
is genuinely wrong with the problem setup (not just "needs a finer
mesh").

## A finding worth knowing: the naive way to check this does NOT work

An initial attempt to verify this property used a simple finite-difference
estimate of the temperature gradient at each boundary node
(`(T[1]-T[0])/dx`). This did NOT show exact conservation -- it converged
toward the right answer as the mesh was refined, but was off by a
meaningful amount at coarse resolutions (for example, roughly 6% low at
`nx=5`). This was not a sign that conservation fails at coarse meshes; it
was a sign that a naive point-gradient is not the same as the
mathematically "consistent" flux a proper finite-element reaction
calculation provides.

The correct way to compute this (the standard finite-element "reaction
force" calculation, analogous to how a reaction force is computed at a
fixed support in structural mechanics) is to evaluate the WEAK FORM's own
residual at the boundary node, before the Dirichlet boundary condition
overwrites that row of the system -- not to differentiate the nodal
temperature values directly. Once computed this way, this project's own
independent solver reproduces the expected conservation property to
machine precision (differences of order `1e-12`), confirmed directly:
the solver's own discrete load vector total and its own weak-form
reaction flux agree to approximately 12-13 significant figures, at every
mesh resolution tested.

`SideDiffusiveFluxIntegral`, the MOOSE postprocessor used in this
exercise, is understood to compute this same mathematically consistent
flux (not a naive point-gradient), which is why this exercise's reference
values assume exact (to within quadrature-approximation precision, see
below) conservation, rather than a mesh-dependent approximate one.

## A smaller, separate source of imprecision: source-term quadrature

Comparing against the TRUE, CONTINUOUS analytic integral of a sinusoidal
source (rather than against the solver's own discrete quantities) shows a
small residual gap that shrinks with mesh refinement (not the same thing
as the conservation property failing) -- this is simply because no
finite-point Gauss quadrature rule can exactly integrate a sine function.
At `nx=20` (the resolution used in this exercise), this gap is
approximately 0.0002, comfortably within the tolerance used below.

## Values used in `g04_conservation.md`

| Substep | Problem | Total flux out (= total heat generated) |
| - | - | -: |
| 1 | G2's sinusoidal source, amplitude 100 | 1256.637061 |
| 2 | Same problem, amplitude 200 (doubled) | 2513.274122 |
| 3 | Step 3's original constant source (800000 W/m^3) | 1600.000000 (exact, no quadrature approximation at all, since a constant integrates exactly regardless of quadrature order) |

Substep 2's value was independently confirmed, not just assumed from
linear scaling: a direct FEM solve with amplitude 200 gave 2513.273768,
matching the doubled value to within the same small quadrature-gap seen
in Substep 1.

## What this does NOT cover

This confirms the underlying conservation mathematics and the specific
numeric targets. It does NOT confirm `SideDiffusiveFluxIntegral`'s exact
parameter names (`variable`, `boundary`, `diffusivity`) match your
installed MOOSE version precisely, though this was confirmed via direct
inspection of MOOSE's own source code, documentation, and a real working
example from an official MOOSE tutorial
(`tutorials/darcy_thermo_mech/step08_postprocessors`) -- stronger
evidence than for most other object-name assumptions in this module. Note
also that this object was renamed from `SideFluxIntegral` on 2021-06-30;
an older MOOSE checkout might still require the old name.

## What to do before fully trusting this exercise

Run `g04_start.i` as given and sum `flux_left` and `flux_right`. If the
total is close to 1256.637061 (within about 0.01), this exercise's
reference values and the conservation principle itself are both
confirmed. If MOOSE reports an unknown object error for
`SideDiffusiveFluxIntegral` specifically, try the older name
`SideFluxIntegral` before assuming anything else is wrong.
