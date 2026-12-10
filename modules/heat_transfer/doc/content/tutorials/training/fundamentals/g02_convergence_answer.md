# G2: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g02_convergence.md).

## Hint 1: Why a sinusoidal source, specifically

Linear elements represent any LINEAR function exactly. For a CONSTANT
source (Step 3) the solution is a quadratic, which linear elements reproduce
exactly at the mesh nodes but not between them. A sinusoidal source removes
that special case as well -- `sin(x)` is not a polynomial of any finite
degree, so the computed solution is no longer exact even at the nodes, and
the L2 error, which measures the error everywhere in the domain, shrinks at
a clean rate as the mesh is refined.

## Hint 2: MOOSE system

The new pieces are a `ParsedFunction` for the (now spatially-varying, not
constant) source term, a `BodyForce` kernel with its `function` parameter
pointing at that function (rather than `BodyForce`'s simpler constant
`value` parameter, which Step 3 used), and a second `ParsedFunction` for
the exact solution, used only by the `ElementL2FunctorError`
postprocessor.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/g02/g02_start.i caption=G2 starting input file.

| Case | nx | Elements | l2_error |
| - | -: | - | -: |
| Substep 1 | 10 | Linear | 0.0259280 |
| Substep 2 | 20 | Linear | 0.00649712 |
| Substep 2 | 40 | Linear | 0.00162523 |
| Substep 3 | 10 | Quadratic | 0.000471033 |
| Substep 4 | 20 | Quadratic | 0.0000589459 |

These values are MOOSE output. The error falls by a factor of 3.99 and then
4.00 for the two linear refinements, and by 7.99 for the quadratic one.

See `gold/PROVENANCE.md` for the full derivation, including a real bug
that was caught and fixed in this exercise's own development (an earlier
version of the error-measurement code used linear interpolation even for
the quadratic solver's results, masking its true, faster convergence
rate) -- a useful reminder that measuring error correctly is itself part
of doing verification correctly.

## If your numbers don't match

- The values above are for the two-dimensional mesh in `g02_start.i`.
  The error norm is an integral over the whole domain, so changing `ymax`
  changes it. The convergence RATIOS (4x per mesh doubling for linear, 8x
  for quadratic) should not change.
- If MOOSE stops with an error saying that the finite element only supports
  order 1 on `QUAD4` elements, the mesh still has four-node elements. Add
  `elem_type = QUAD9` to the mesh generator.

!content pagination previous=tutorials/training/fundamentals/g02_convergence.md next=tutorials/training/fundamentals/g03_mms.md
