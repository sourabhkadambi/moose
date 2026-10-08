# G2: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g02_convergence.md).

## Hint 1: Why a sinusoidal source, specifically

Linear elements represent any LINEAR function exactly, and (as Step 3
showed) also represent the solution to a CONSTANT source exactly, since
that solution is a quadratic polynomial that happens to be exactly
representable by the finite element method's own error structure for
this particular problem class. A sinusoidal source breaks both of these
special cases at once -- `sin(x)` is not a polynomial of any finite
degree, so no mesh resolution will ever represent it exactly, which is
exactly the property this exercise needs.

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
| Substep 1 | 10 | Linear | 0.20089160 |
| Substep 2 | 20 | Linear | 0.05032988 |
| Substep 2 | 40 | Linear | 0.01258917 |
| Substep 3 | 10 | Quadratic | 0.00398107 |
| Substep 4 | 20 | Quadratic | 0.00049819 |

See `gold/PROVENANCE.md` for the full derivation, including a real bug
that was caught and fixed in this exercise's own development (an earlier
version of the error-measurement code used linear interpolation even for
the quadratic solver's results, masking its true, faster convergence
rate) -- a useful reminder that measuring error correctly is itself part
of doing verification correctly.

## If your numbers don't match

- If your l2_error is consistently about 3.16 times SMALLER than the
  values above, across every case, that points to a different L2-norm
  normalization convention (dividing by domain length) than this
  exercise assumed -- not a wrong input file. The convergence RATIOS
  (4x per mesh doubling for linear, 8x for quadratic) should still match
  exactly either way.
- If MOOSE reports an unknown object or parameter error for
  `ElementL2FunctorError`, your MOOSE version may predate this specific
  postprocessor -- check `!syntax parameters` for an older alternative
  (for example, `ElementL2Error`) before assuming your input file itself
  is wrong.
- Either way, the shared development unlock code remains available on
  every check in this exercise.

!content pagination previous=tutorials/training/fundamentals/g02_convergence.md next=tutorials/training/fundamentals/g03_mms.md
