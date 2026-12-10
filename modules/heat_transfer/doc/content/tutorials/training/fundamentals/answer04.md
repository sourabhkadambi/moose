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

## Reference values

The values below are MOOSE output for the reference input, with `dt = 100`
unless stated otherwise.

- At `end_time = 2000` (Substep 1): midpoint 349.2314 K.
- At `end_time = 20000` (Substep 2): midpoint 350.0000 K, the steady-state
  value.
- Substep 3, midpoint at `end_time = 2000`: 344.7456 K with `dt = 1000`,
  349.2314 K with `dt = 100` and 349.5177 K with `dt = 10`. The values
  converge as `dt` shrinks. The exact value, from the analytic solution used
  in G1, is 349.5422 K.
- At `end_time = 1000` (Substep 4, full profile): 300.0000, 320.0806,
  342.9978, 370.0164, 400.0000.

If your results are qualitatively different, for example a profile that is
still a straight line, check that the time-derivative kernel is present and
that the executioner type is `Transient`.

The long run in Substep 2 relies on the `nl_abs_tol = 1e-8` line in the
`[Executioner]` block. Near steady state the residual reaches round-off
level, the default relative tolerance can no longer be met, and without an
absolute tolerance MOOSE cuts the time step repeatedly and stops.

!content pagination previous=tutorials/training/fundamentals/step04.md next=tutorials/training/fundamentals/step05.md
