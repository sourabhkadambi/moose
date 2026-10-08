# Provenance of G2's reference values

**These values come from independently-implemented P1 (linear) and P2
(quadratic) finite-element solvers, written and run in this environment,
not from MOOSE itself.** This exercise carries TWO distinct, genuine
uncertainties, both clearly flagged below -- more than any other exercise
in this module, because it is the first to require a MOOSE object this
derivation cannot fully confirm.

## Why this problem needed a genuinely new physics setup

Every other exercise in this module's common foundation is EXACTLY
representable by linear finite elements, at any mesh resolution -- this
is precisely why Steps 1-3 could rely on an exactness argument at all.
That same property makes those problems USELESS for demonstrating mesh
convergence: refining the mesh would show zero improvement, because
there is no discretization error to reduce in the first place.

This exercise uses a manufactured, sinusoidal heat source specifically
because its exact solution is NOT a polynomial, so linear (and quadratic)
elements can only approximate it, producing real, measurable
discretization error that genuinely shrinks as the mesh is refined --
exactly what this exercise needs to demonstrate.

## The manufactured problem

Exact solution: `T(x) = 300 + 100*sin(pi*x/L)`, which naturally satisfies
`T(0) = T(L) = 300` (both ends fixed at the same value, with the sine
term building a 100 K bump in the middle, peaking at exactly 400 K).
Substituting into the steady governing equation
`k*d^2T/dx^2 + Q(x) = 0` gives the required source term:

```
Q(x) = k * A * (pi/L)^2 * sin(pi*x/L)
```

With `k=10`, `A=100`, `L=0.1`: `Q(x) = 986960.4401 * sin(pi*x/0.1)`
W/m^3.

## A real bug caught and fixed during this derivation

An early version of this derivation's error-measurement code used naive
linear interpolation between nodes to build a dense comparison grid, even
when evaluating the QUADRATIC (P2) solver's results. This discarded the
true quadratic shape of the P2 solution between nodes, introducing a
spurious additional error that happened to also scale as O(h^2) --
masking the P2 solver's genuinely faster O(h^3) convergence and making it
look identical to the P1 solver's O(h^2) rate. This was caught by
recognizing the result contradicted well-established finite element
theory (L2-norm convergence for degree-`k` elements should be
`O(h^(k+1))`, a standard result -- not something this derivation
invented), not by a test. Fixed by correctly evaluating the true
quadratic interpolant within each element when measuring error. The
corrected results (below) match theory exactly.

## Confirmed convergence rates (ratio between successive mesh refinements)

| Elements | Theoretical L2 rate | Observed ratio (doubling the mesh) |
| - | - | - |
| P1 (linear) | O(h^2) -> ratio 4.0 | 3.991, 3.998 (confirmed) |
| P2 (quadratic) | O(h^3) -> ratio 8.0 | 7.991, 7.998 (confirmed) |

**These ratios are robust and scale-invariant** -- they do not depend on
which L2-norm normalization convention is used (see below), since any
constant scaling factor cancels out of a ratio between two values using
the same convention.

## Absolute L2 error values (standard, un-normalized convention)

| Case | nx | L2 error |
| - | -: | -: |
| P1 | 10 | 0.20089160 |
| P1 | 20 | 0.05032988 |
| P1 | 40 | 0.01258917 |
| P2 | 10 | 0.00398107 |
| P2 | 20 | 0.00049819 |
| P2 | 40 | 0.00006229 |

## Uncertainty 1: the `ElementL2FunctorError` postprocessor

This exercise uses `type = ElementL2FunctorError` with `approximate = T`
and `exact = exact_fn` to have MOOSE itself compute the L2 error, rather
than asking the learner to compute it by hand from point values (point
values turn out to be a poor way to observe convergence for this
specific problem -- see "A note on why point values were NOT used," in
`g02_convergence.md`). This object's existence was confirmed via direct
inspection of MOOSE's own source code and test-coverage reports
(`mooseframework.inl.gov`'s doxygen and coverage pages), which is
stronger evidence than documentation alone. However, it is part of
MOOSE's "Functor" system, a relatively modern architectural feature --
there is a real possibility this exact object, or its exact parameter
names (`approximate`, `exact`), may not exist in an older MOOSE
checkout.

**Built-in sanity check for this risk**: if MOOSE reports an "unknown
object" or "unknown parameter" error for `ElementL2FunctorError`, check
`!syntax parameters` for an older or renamed L2-error postprocessor (for
example, `ElementL2Error`, which has existed in MOOSE for longer, though
with a plain `variable=`/`function=` parameter pair rather than
`approximate=`/`exact=`) before assuming the rest of this exercise is
wrong.

## Uncertainty 2: L2-norm normalization convention

The standard mathematical L2 norm is `sqrt(integral of (u-u_exact)^2 dx)`
-- the convention used for every value in this document. Some
implementations instead report an RMS-style AVERAGE, dividing by the
domain length before taking the square root, which would make every
value above smaller by a factor of `sqrt(L) = sqrt(0.1) = 0.3162`.

**Built-in sanity check for this risk**: if your computed L2 error is
consistently about 3.16 times smaller than the values above, across
every case, that is a strong signal of this specific normalization
difference, not a wrong input file -- the CONVERGENCE RATIOS (4.0 and
8.0) should still match exactly either way, since they do not depend on
this convention at all.

## What to do before fully trusting this exercise

Run `g02_start.i` as given (`nx=10`, linear elements) and compare the
`l2_error` postprocessor's value against 0.20089160. If it is close but
off by roughly a factor of 3.16, suspect the normalization convention
discussed above. If the object itself fails to parse, suspect an
older MOOSE version lacking this specific postprocessor. Either way, the
convergence RATIOS as the mesh is refined (not the absolute starting
value) are the most robust, trustworthy part of this exercise's reference
data.
