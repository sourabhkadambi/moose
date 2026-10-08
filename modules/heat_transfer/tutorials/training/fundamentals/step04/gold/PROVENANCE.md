# Provenance of Step 4's gold values and expected answers

**These values were produced by an independent transient finite-element
solver implemented from scratch in Python, not by running MOOSE.** This
environment cannot run MOOSE. Treat them as provisional until checked
against a real run -- and read the tolerance discussion below carefully,
since this step has a genuinely different (and weaker) basis of
confidence than Steps 1-3, 5, or 6.

## What was actually computed, and how

A full 1D linear (P1) finite-element solver was implemented, using the
EXACT mesh spacing MOOSE's input file specifies (`nx = 20` elements
across `L = 0.1`, i.e. `dx = 0.005`), with a standard CONSISTENT
(non-lumped) mass matrix -- the conventional Galerkin FEM formulation,
which is the standard default for this kernel combination. Time was
advanced using Backward (Implicit) Euler, which is believed to be MOOSE's
default `TimeIntegrator` scheme for a `Transient` executioner with no
explicit `[TimeIntegrator]` block (as this exercise's input files have),
though this specific default was not independently confirmed against
MOOSE's documentation or source in this environment.

This is a REAL numerical simulation of the same governing PDE with the
same spatial discretization MOOSE will use, not an analytic shortcut or a
guess -- the material parameters (`k = 10`, `specific_heat = 500`,
`density = 8000`) and boundary/initial conditions were taken directly
from `step04_solution.i`. The solver was sanity-checked by running it to
a very long time and confirming it converges to the exact linear
steady-state profile (350 K at the midpoint for the 300/400 K boundary
pair), which it does to four decimal places.

## Why this step's confidence is lower than Steps 1-3, 5, and 6

Every other derived step in this module relies on a fact about the SPACE
discretization only (1D linear FEM is nodally exact for a given steady
problem), which is independent of any time-stepping scheme. This step is
different: the actual numeric answer at a SPECIFIC, finite time depends
on which time-integration scheme and step size MOOSE actually uses by
default, which was assumed (Backward Euler) rather than confirmed. A
different scheme (for example, Crank-Nicolson, which some MOOSE
`Transient` configurations use) would produce a noticeably different
numeric answer at the same `dt` and `end_time`, even though both schemes
would converge to the SAME steady-state answer given enough time.

**This is why Substep 1's tolerance is deliberately wide (2 K absolute)**
rather than the tight 0.01 K tolerance used everywhere else in this
module -- wide enough to accommodate a plausible scheme mismatch, while
still catching a answer that is wildly wrong (off by tens of degrees).
**Substep 2's tolerance is tighter (0.5 K)** because its very long
`end_time` makes the result close to the exact, scheme-independent
steady-state value regardless of which reasonable scheme was actually
used.

## Derivation (values used in `step04.md`)

Governing equation: `rho * cp * dT/dt = k * d^2T/dx^2`, `T(0,t) = 300`,
`T(L,t) = 400` for `t > 0`, `T(x,0) = 300` everywhere.

| Substep | dt | end_time | Midpoint T (K) | Notes |
| - | -: | -: | -: | - |
| 1 | 100 | 2000 | 349.2314 | Primary check, wide tolerance (see above) |
| 2 | 100 | 20000 | 350.0000 | Converged to steady state; tight tolerance |
| 3, dt=1000 | 1000 | 2000 | 344.7456 | Qualitative comparison only, not graded |
| 3, dt=100 | 100 | 2000 | 349.2314 | Same as Substep 1 |
| 3, dt=10 | 10 | 2000 | 349.5177 | Qualitative comparison only, not graded |
| 4 (full profile) | 100 | 1000 | see gold CSV | Chosen as the exercise's fixed, specific time |

Substep 4's full five-point profile at `end_time = 1000`:
300.0000, 320.0806, 342.9978, 370.0164, 400.0000

## What this does NOT cover

This confirms a real numerical simulation of this PDE, with the correct
spatial discretization, produces these values under the ASSUMPTION of
Backward Euler time-stepping. It does NOT confirm that assumption is
actually MOOSE's default, nor that `HeatConductionTimeDerivative`'s
`specific_heat`/`density_name` parameters are spelled correctly for your
installed version.

**Built-in sanity check for this specific risk:** Substep 2's long-time
answer (350 K) is scheme-independent and should match almost exactly
regardless of which scheme MOOSE actually uses. If Substep 2 passes but
Substep 1 consistently fails outside its wide tolerance, that specifically
points to a time-integration-scheme mismatch (not a wrong input file) as
the most likely explanation -- the development unlock code is there for
exactly this situation.

## What to do before fully trusting this exercise

Run `step04_solution.i` as given (`dt=100`, `end_time=2000`) and compare
its midpoint value against 349.2314 using the wide 2 K tolerance already
built into the check. If it passes, Substep 1's scheme assumption was
correct (or close enough). If it fails, try Substep 2's long-time case
first to isolate whether the issue is the time-scheme assumption
specifically (Substep 2 should still pass) or something more fundamental
with the input file (both would fail).
