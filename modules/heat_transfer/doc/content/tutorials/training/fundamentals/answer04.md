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

!listing modules/heat_transfer/tutorials/training/fundamentals/step04/step04_solution.i caption=Reference Step 4 solution (end_time=2000).

## Why there are no specific numeric answers on this page yet

Unlike Steps 1-3, a transient result depends on MOOSE's specific default
time-integration scheme and solver tolerances — details this environment
cannot confirm without actually running MOOSE. Rather than present
fabricated numbers with false confidence, this page describes what to
expect qualitatively:

- At `end_time = 2000` (Substep 1), the midpoint temperature should be
  somewhere between 300 K (the initial condition) and 350 K (Step 1's
  steady-state midpoint for these boundary values) — NOT equal to either
  one exactly, and not outside that range.
- At a much longer `end_time` (Substep 2), the midpoint should be much
  closer to 350 K than the Substep 1 result was.
- Smaller `dt` values (Substep 3) should change the answer by a
  progressively smaller amount — if halving `dt` barely changes your
  result, your timestep is probably already fine for this purpose.

If your own results don't follow these qualitative patterns, that is worth
investigating before trusting the rest of the exercise — it would suggest
either an error in the input file (check the `HeatConductionTimeDerivative`
parameter names against your installed MOOSE version's actual syntax
first) or a genuine misunderstanding worth tracking down.

!content pagination previous=tutorials/training/fundamentals/step04.md next=tutorials/training/fundamentals/step05.md
