# Provenance of G3's reference values

**These values come from a chosen manufactured solution and its exactly
derived source term, not from running MOOSE.** This is the Method of
Manufactured Solutions (MMS) itself -- the exact reference is not a
by-product of some other calculation, it IS the point of the method.

## What MMS actually is, and why it is different from G1 and G2

G1 compared a transient run against an analytic solution that happened to
exist for that particular physical problem. G2 used a source term chosen
specifically because the resulting problem happened to have no exact
polynomial solution. MMS inverts this logic entirely: CHOOSE ANY
convenient function as the "solution" first (with no requirement that it
correspond to any physically meaningful problem), then DERIVE whatever
source term would be required to make the governing equation produce
that exact function. This lets you test a code's correctness using an
arbitrarily complex, exactly-known solution, regardless of whether the
underlying physical problem you actually care about has a convenient
closed form at all.

## The manufactured solution chosen for this exercise

```
T_mms(x) = 300 + 50*(x/L) + 40*sin(1.5*pi*x/L)
```

Chosen deliberately with a non-integer-multiple frequency
(`1.5*pi/L`, not `2*pi/L` or `pi/L`) specifically to avoid the sine term
coincidentally vanishing at the standard sample points -- an earlier,
simpler choice using `2*pi/L` was checked and rejected for exactly this
reason, since it would have made the full-profile check at the standard
sample points insensitive to whether the sinusoidal term was implemented
correctly at all.

This gives clean boundary values, `T(0) = 300`, `T(L) = 310`, with a
non-trivial, asymmetric curve in between -- deliberately different in
character from G2's symmetric bump (both ends the same, source peaking
in the middle).

## Deriving the required source term

Substituting into the steady governing equation
`k*d^2T/dx^2 + Q(x) = 0`:

```
d^2T/dx^2 = 40 * (-(1.5*pi/L)^2) * sin(1.5*pi*x/L)    (the linear term's second derivative is 0)
Q(x) = -k * d^2T/dx^2 = k * (1.5*pi/L)^2 * 40 * sin(1.5*pi*x/L)
```

With `k=10`, `L=0.1`: `Q(x) = 888264.3961 * sin(47.123890 * x)`.

## Verification: an independent FEM solve reproduces the manufactured solution

As a direct check (this IS the verification MMS is meant to provide, not
an optional extra), an independently-implemented P1 finite-element solver
was run with this exact source term and these exact boundary conditions,
confirming it reproduces `T_mms` closely, with error shrinking as the
mesh is refined -- exactly the behavior correctly-implemented code should
show:

| nx | FEM midpoint value | Exact T_mms(0.05) | Difference |
| -: | -: | -: | -: |
| 20 | 353.284375 | 353.284271 | 0.00010 |
| 40 | 353.284278 | 353.284271 | 0.00001 |
| 80 | 353.284272 | 353.284271 | 0.0000004 |

## Full profile used in `g03_mms.md`

300.0000, 349.455181, 353.284271, 322.192663, 310.0000

## What this does NOT cover

This confirms the manufactured solution and its derived source term are
mathematically self-consistent, and that an independently-implemented
solver reproduces them. It does NOT confirm `ParsedFunction`'s exact
expression syntax matches your installed MOOSE version precisely (the
expression used here, `888264.3961 * sin(47.123890 * x)`, uses only
basic arithmetic and `sin`, both of which are confirmed, long-standing
`ParsedFunction` capabilities with very low risk of a syntax mismatch).

## What to do before fully trusting this exercise

Run `g03_start.i` as given and compare the full profile against the
values above. Since the mesh (`nx=20`) already gives agreement to better
than 0.001 K against the exact manufactured solution (per the table
above), a real MOOSE run should match these values very closely if the
input file is correct.
