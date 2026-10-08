# G4: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g04_conservation.md).

## Hint 1: Why this check works regardless of mesh resolution

A standard (Galerkin) finite element discretization, built from the same
weak form the solver actually assembles, conserves the discretized
source term exactly against the discretized boundary reaction -- this is
a structural property of how the method is built, not something that
only becomes true in the limit of a fine mesh. This is directly analogous
to how a correctly-modeled structural mechanics problem's reaction forces
at its supports must exactly balance the applied loads, regardless of how
coarse or fine the mesh is.

## Hint 2: MOOSE system

`SideDiffusiveFluxIntegral` computes a side integral of
`-diffusivity * grad(variable) . n` over the specified boundary, using
the outward normal -- summing this over every boundary where heat can
leave gives the total outward heat flow.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/g04/g04_start.i caption=G4 starting input file.

| Substep | Problem | Expected total flux out |
| - | - | -: |
| 1 | Sinusoidal source, amplitude 100 | 1256.637061 |
| 2 | Sinusoidal source, amplitude 200 | 2513.274122 |
| 3 | Step 3's constant source (800000) | 1600.000000 |

See `gold/PROVENANCE.md` for the full derivation, including a real
finding from this exercise's own development: a naive finite-difference
estimate of the boundary flux does NOT show exact conservation (it was
off by several percent at coarse mesh resolutions), while the
mathematically consistent "weak-form reaction" calculation -- which
`SideDiffusiveFluxIntegral` is understood to compute -- matches to
machine precision at every resolution tested.

## If your numbers don't match

- A small discrepancy (less than the built-in tolerance) is expected for
  the sinusoidal-source substeps, due to Gauss quadrature not integrating
  a sine function exactly -- Substep 3's constant source has no such
  gap, and should match more precisely.
- If MOOSE reports an unknown object error for `SideDiffusiveFluxIntegral`
  specifically, try the older name `SideFluxIntegral` (this object was
  renamed in MOOSE on 2021-06-30) before assuming anything else is
  wrong.
- The shared development unlock code remains available on every check.

!content pagination previous=tutorials/training/fundamentals/g04_conservation.md next=tutorials/training/fundamentals/index.md
