# Step 4: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step04.md).

## Hint 1: Physics

A transient conduction problem adds a time-derivative term to the governing
equation:

!equation
\rho c_p \frac{\partial T}{\partial t} - k \frac{\partial^2 T}{\partial x^2} = 0,

compared to Step 1's steady equation, which has no time-derivative term at
all. The bar starts at a uniform temperature and gradually evolves toward
the steady-state profile Step 1 already found for the same boundary
values, as time goes to infinity. At any FINITE time, the solution is
somewhere between the initial condition and that steady-state profile —
closer to the initial condition at small times, closer to the steady
profile at large times.

## Hint 2: MOOSE system

The time-derivative term is added inside the `[Kernels]` block, alongside
the existing `HeatConduction` kernel — both contribute to the same
residual. `HeatConductionTimeDerivative` is the module-specific kernel for
this term, and it needs both a density and a specific-heat material
property to be available, which the starting input already provides.

## Hint 3: Required information

The new kernel must specify:

- the variable it applies to; and
- the density and specific-heat properties to use.

The `[Executioner]` block must also change from `Steady` to `Transient`,
with a chosen `dt` and `end_time`.

## Reference solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_solution.i caption=Reference Step 4 solution, end time 2000.

## Reference values, and why this step's tolerance is wider than Steps 1-3

This exercise's checks now use real reference values, produced by an
independent transient finite-element solver (not MOOSE itself) using the
same mesh, material properties, and boundary/initial conditions as this
input file. See `gold/PROVENANCE.md` for the full derivation. Unlike
Steps 1-3's exactness arguments, this step's answer at any specific
finite time genuinely depends on which time-integration scheme MOOSE
actually uses by default (assumed here to be Backward Euler, not
independently confirmed) -- which is why Substep 1's tolerance (2 K) is
much wider than elsewhere in this module.

- At `end_time = 2000` (Substep 1): midpoint 349.2314 K.
- At `end_time = 20000` (Substep 2): midpoint 350.0000 K (the exact
  steady-state value -- this check is tight, 0.5 K, since a long enough
  run should approach the steady state regardless of which reasonable
  time-integration scheme was actually used).
- Substep 3's three `dt` values should show the midpoint CONVERGING
  toward Substep 1's answer as `dt` shrinks (1000 -> 344.75, 100 ->
  349.23, 10 -> 349.52) -- this stays an ungraded, qualitative
  comparison, since the pedagogical point is the convergence pattern
  itself, not a single target number.
- At `end_time = 1000` (Substep 4, full profile): 300.0000, 320.0806,
  342.9978, 370.0164, 400.0000.

If your own results fall well outside these values -- not just slightly
outside the built-in tolerance, but qualitatively different (for example,
a profile that is still a straight line, or a midpoint value outside the
300-350 K range entirely) -- that points to an error in the input file
(check `HeatConductionTimeDerivative`'s parameter names against your
installed MOOSE version first) rather than this derivation being wrong.
G1, later in the graduate track, compares this step's approach against an
independent, rigorous analytic solution for the same problem, which
agrees with these values to within 0.31 K -- further evidence these
numbers are reasonable.

!content pagination previous=tutorials/training/fundamentals/step04.md next=tutorials/training/fundamentals/step05.md
