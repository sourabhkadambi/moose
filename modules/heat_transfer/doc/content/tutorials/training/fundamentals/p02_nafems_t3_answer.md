# P2: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/p02_nafems_t3.md).

## Hint 1: Why the boundary condition needs a Function, not a constant

`DirichletBC` (used throughout the rest of this module) fixes a boundary
to a single constant value for the whole simulation. This benchmark's
boundary value changes continuously with time
(`100*sin(pi*t/40)`), so it needs `FunctionDirichletBC` instead, paired
with a `ParsedFunction` using MOOSE's built-in time variable, `t`.

## Hint 2: MOOSE system

`HeatConductionTimeDerivative` (already used in Step 4) provides the
transient term; `FunctionDirichletBC` provides the time-varying boundary
condition, new to this exercise.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/p02/p02_start.i caption=P2 starting input file.

Target (the benchmark's own official reference solution): **36.60**, at
`x=0.08 m`, `t=32 s`.

MOOSE's own published verification results for this exact benchmark:

| Element type | Coarse mesh (5 elements) | Fine mesh (10 elements) |
| - | -: | -: |
| Linear (EDGE2) | 40.3 (+10.1%) | 36.9 (+0.8%) |
| Quadratic (EDGE3) | 35.9 (-1.9%) | 36.1 (-1.4%) |

See `gold/PROVENANCE.md` for the full specification and a discrepancy
found across independently-published sources regarding this benchmark's
exact target time (32 vs. 36 seconds).

## If your numbers don't match

This benchmark is well-known to be sensitive to mesh and element choice
-- a result anywhere in the range shown in the table above (roughly 36 to
40) is consistent with a correctly-implemented input file, not a sign of
error. A result wildly outside this range (for example, negative, or far
above 100) would suggest an actual problem with the input file, most
likely the `FunctionDirichletBC` setup.

!content pagination previous=tutorials/training/fundamentals/p02_nafems_t3.md next=tutorials/training/fundamentals/p03_convection_radiation.md
