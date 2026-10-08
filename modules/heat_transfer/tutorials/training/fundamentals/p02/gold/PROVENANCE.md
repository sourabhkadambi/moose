# Provenance of P2's gold values

**This is a real, published, industry-standard benchmark -- the target
value is not derived by this project, it is the official NAFEMS
reference solution.** NAFEMS (originally the National Agency for Finite
Element Methods and Standards, UK) published this exact problem in "The
Standard NAFEMS Benchmarks," 1990. This specific problem is commonly
referred to simply as "T3."

## The published problem specification

Confirmed from MOOSE's own official verification page
(`modules/heat_transfer/nafems_t3_verif.html`) and independently
cross-checked against two other finite-element codes' own documentation
of this same benchmark (Altair OptiStruct, FEATool Multiphysics), all
in close agreement on the core setup:

- A bar of length 0.1 m, cross-section 0.01 m x 0.01 m.
- Material: thermal conductivity 35.0 W/m-K, specific heat
  440.5 J/kg-K, density 7200 kg/m^3.
- One end fixed at `T=0`. The other end driven by a time-varying
  temperature, `T = 100*sin(pi*t/40)`.
- Initial condition: `T=0` everywhere.
- No internal heat generation, no heat flux through the sides.
- Target: the temperature at `x=0.08 m` at the end of the simulation.

## A real discrepancy found across sources, worth being upfront about

MOOSE's own page states the simulation runs for 32 seconds total, with
the target value sought at that end time. An independent source
(FEATool's documentation of the same benchmark) states the target time
is 36 seconds instead. This exercise follows MOOSE's own convention
(`end_time = 32`), since that is the source most directly relevant to
building a MOOSE-based exercise -- but this specific discrepancy across
independently-published sources is noted here rather than silently
resolved, since it was not possible to adjudicate which source more
accurately reflects the ORIGINAL 1990 NAFEMS publication without access
to that primary document.

## The target value, and why this exercise's tolerance is deliberately wide

An independent source (Altair OptiStruct's own verification
documentation of this same benchmark) states the official target value
is 36.60 (in the original benchmark's units, degrees Celsius -- treated
here as numerically equivalent to Kelvin for this problem, since only
temperature DIFFERENCES from a zero-valued initial/boundary condition
matter to the governing equation, not the absolute temperature scale
chosen).

**Critically, this is a benchmark known to be sensitive to mesh and
element-type choice -- even a correct implementation is not expected to
match 36.60 closely.** MOOSE's own published verification results (same
source as above) show differences from this target ranging from -1.9% to
+10.1%, depending on mesh resolution (5 vs. 10 elements) and element
order (linear EDGE2 vs. quadratic EDGE3):

| Element type | Coarse mesh | Fine mesh |
| - | -: | -: |
| EDGE2 (linear) | 40.3 (+10.1%) | 36.9 (+0.8%) |
| EDGE3 (quadratic) | 35.9 (-1.9%) | 36.1 (-1.4%) |

This exercise's tolerance (2.0, roughly 5.5% of the target value) is set
to accommodate a reasonable range of valid results, consistent with
MOOSE's own published verification showing the fine-mesh cases landing
within about 1-2% of the target. A result noticeably outside this range
(for example, close to the coarse-mesh EDGE2 result above) would suggest
the mesh is too coarse for this specific benchmark, not necessarily that
the input file itself is wrong.

## What this does NOT cover

This confirms the problem specification itself, cross-checked across
three independent sources. It does not confirm that
`HeatConductionTimeDerivative`'s exact parameter spelling matches your
installed MOOSE version (already used successfully in Step 4, so this
carries the same, already-understood risk level as that exercise, not a
new one), nor that `FunctionDirichletBC` (a time-varying Dirichlet
boundary condition, new to this module) exists with exactly this name
and a `function=` parameter in your installed version -- this is a
long-standing, basic MOOSE capability, but was not independently
re-confirmed via source inspection the way some other objects in this
project have been.

## What to do before fully trusting this exercise

Run `p02_start.i` as given. If your result falls between roughly 35 and
38, you are consistent with MOOSE's own published verification results
for this benchmark. If it is far outside this range (for example, above
40 or below 30), suspect the input file (particularly the
`FunctionDirichletBC` setup or the time-integration parameters) before
assuming this benchmark's own well-known mesh sensitivity is the
explanation.
