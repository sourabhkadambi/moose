# Provenance of Step 5's gold values and expected answers

**These values were derived numerically, not produced by running MOOSE.**
This environment cannot run MOOSE. Treat them as provisional until
checked against a real run -- same standing caveat as Steps 2-3, but with
a different, and in some ways stronger, basis of confidence than either.

## Why this case can be solved exactly, despite the nonlinearity

Radiation's `T^4` dependence makes this problem genuinely nonlinear in
general. But this specific problem has a structural simplification that
Steps 4-6's other nonlinear cases do not share: there is **no volumetric
source anywhere**, and the **only boundary condition affected by the
nonlinearity is the right boundary's own energy balance** -- the left
boundary is a plain fixed Dirichlet value, and the interior has no source
term at all.

For any 1D steady conduction problem with a fixed temperature at one end
and NO source, the temperature profile between that end and whatever the
OTHER boundary's actual value turns out to be is **exactly linear** --
this is precisely the same fact Step 2's exactness argument already
established. This means the entire nonlinear boundary-condition physics
reduces to finding a SINGLE unknown number: the surface temperature `Ts`
at the right boundary. Once `Ts` is known, the whole profile follows
immediately from the same linear-interpolation formula as Steps 1-2.

`Ts` itself was found by solving the steady energy balance at the
boundary (conductive flux arriving must equal convective and/or radiative
flux leaving) as a single nonlinear algebraic equation in one unknown,
using `scipy.optimize.brentq` (a bracketed, derivative-free root-finder),
NOT by attempting to re-derive or approximate MOOSE's own nonlinear
Newton solve. Given the interior is exactly linear regardless of
discretization (the same argument Steps 1-2 already established), this
reduced one-variable equation is mathematically equivalent to what
MOOSE's full nonlinear FEM solve would also converge to for this specific
problem -- not an approximation of it.

## Derivation

Governing balance at the right boundary (`x = L`), conduction arriving
from the hot left boundary equals convective and/or radiative losses
leaving to the environment:

```
k * (T_left - Ts) / L = h * (Ts - T_inf) + eps * sigma * (Ts^4 - T_surr^4)
```

With `k = 10`, `L = 0.1`, `T_left = 500`, and
`sigma = 5.670374419e-8 W/(m^2.K^4)` (Stefan-Boltzmann constant). Once
`Ts` is found, the full profile is:

```
T(x) = T_left + (Ts - T_left) * (x / L)
```

Values used in `step05.md`:

| Case | h (W/m^2-K) | eps | T_inf / T_surr (K) | Ts (K) | Heat flux (W/m^2) |
| - | -: | -: | -: | -: | -: |
| Substep 1 (baseline convective) | 50 | - | 300 | 433.3333 | 6666.6667 |
| Substep 2, low h | 10 | - | 300 | 481.8182 | 1818.1818 |
| Substep 2, high h | 200 | - | 300 | 366.6667 | 13333.3333 |
| Substep 3 (radiative only) | - | 0.8 | 300 | 479.6617 | 2033.8339 |
| Substep 4 (combined) | 50 | 0.8 | 300 | 425.8383 | 7416.1710 |

Substep 4's full five-point profile (combined case):
500.0000, 481.4596, 462.9191, 444.3787, 425.8383

## What this does NOT cover

This confirms the reduced one-variable equation's mathematics is correct,
and that the general "linear interior, nonlinear boundary" structure
genuinely applies to this problem. It does NOT confirm:

- That the actual MOOSE object names used in the input files
  (`ConvectiveHeatFluxBC` and whatever radiative boundary condition object
  is actually used) exist with exactly these names in your installed
  MOOSE version, or that their parameters are spelled as assumed
  (`T_infinity`, `heat_transfer_coefficient`, and analogous names for the
  radiative case).
- That those objects' SIGN conventions match the energy balance written
  above (i.e., that a positive `heat_transfer_coefficient` and positive
  emissivity genuinely remove heat from the domain, as assumed, rather
  than add it).

**Built-in sanity check for this specific risk:** every case's solved
surface temperature falls strictly between the environment temperature
(300 K) and the hot boundary (500 K), which is physically required
regardless of which specific object implements the boundary condition.
If a learner's real MOOSE run produces a surface temperature outside this
range, or increases as expected quantities (like `h`) increase rather
than decrease (compare Substep 2's two cases: higher `h` must produce a
surface temperature CLOSER to 300 K, not farther from it), that is a
clear, self-diagnosing signal of a sign-convention or object-identity
problem, not a reason to doubt this derivation.

## What to do before fully trusting this exercise

Run `step05_solution.i` with `heat_transfer_coefficient = 50` and compare
the resulting surface temperature against 433.3333 K above. If it
converges to something well outside the 300-500 K range, or if the
direction of change with `h` is reversed from Substep 2's table, suspect
the specific object/parameter names or sign convention before suspecting
this derivation's mathematics.
