# Provenance of step02_flux8000_out.csv

**This gold file was derived analytically, not produced by running MOOSE.**
Every other gold file in this package (Step 1's `step01_solution_out.csv`
and `step01_reversed_out.csv`) came from an actual MOOSE solve. This one
did not, because this environment cannot run MOOSE. Treat this file as
provisional until it has been checked against a real run.

## Why the analytic value should be trustworthy

This problem (1D steady conduction, constant thermal conductivity, no
volumetric source, one Dirichlet boundary and one flux boundary) has an
exact closed-form solution: temperature varies linearly between the two
boundaries. For this specific class of problem, a standard linear (first-
order Lagrange) finite-element discretization reproduces the exact
solution AT THE NODES, with no discretization error, because the true
solution lies exactly in the span of the linear basis functions used by
the elements. This is a well known exactness property of 1D linear finite
elements for the steady diffusion equation with no source term (see, e.g.,
Strang & Fix). Only the solver's convergence tolerance should separate the
computed values from the exact ones, at the same ~1e-9-level noise already
visible in Step 1's real MOOSE-generated gold files.

Derivation used for this file (k = 10 W/m-K, L = 0.1 m, T(0) = 300 K,
NeumannBC value = 8000, interpreted as k * dT/dx at the right boundary's
outward normal):

```
slope m = value / k = 8000 / 10 = 800 K/m
T(x) = 300 + 800 * x
T(0.000) = 300.0
T(0.025) = 320.0
T(0.050) = 340.0
T(0.075) = 360.0
T(0.100) = 380.0
```

## What this reasoning does NOT cover

This exactness argument is specific to this problem class: linear material
properties, no source term, 1D-equivalent geometry, and a correctly-applied
boundary condition. It does NOT establish that the *input file itself* is
free of bugs — a wrong boundary name, a sign error in a BC, or a
misunderstood MOOSE object default would make the actual MOOSE output
disagree with this file, even though the underlying math is correct. The
math only guarantees that IF the input file is implemented as intended,
THEN the solver's output will match this file to high precision.

## What to do before trusting this exercise

Run `step02_start.i` with a `NeumannBC` of `value = 8000` added to the
`right` boundary (matching `step02_solution.i`'s pattern but with this
value substituted) and compare the resulting CSV against this file. If
anything disagrees, that discrepancy is the more trustworthy signal — it
means either this derivation or the input file has an error, and the
MOOSE run is the tiebreaker, not this file.

This same exactness argument also applies to the other analytically-derived
numeric checks in `step02.md` (the Substep 2, 3, and 4 predicted midpoint
and boundary values), for the same reason and with the same caveat.
