# Step 5: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/step05.md).

## Hint 1: Physics

A convective boundary condition exchanges heat with an environment at a
fixed "far-field" temperature, at a rate proportional to the temperature
difference:

!equation
q = h (T_{surface} - T_\infty).

A radiative boundary condition does the same thing conceptually, but the
rate depends on the FOURTH power of absolute temperature:

!equation
q = \varepsilon \sigma (T_{surface}^4 - T_\infty^4).

This is why radiation becomes relatively more important at high absolute
temperatures (as in this exercise's 500 K hot end) than it would be near
room temperature, where the fourth-power difference is much smaller.

## Hint 2: MOOSE system

Both conditions are applied inside the `[BCs]` block, replacing or
supplementing the `DirichletBC` pattern used in earlier steps. Unlike a
`DirichletBC`, these do not fix the boundary temperature directly — the
surface temperature becomes part of what the solver determines, balanced
against how much heat conduction delivers to that boundary from the hot
end.

## Reference solution (Substep 1, convective boundary only)

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution.i caption=Reference Step 5 solution (convective boundary, Substep 1).

## Why there are no specific numeric answers on this page

This problem is nonlinear (especially once radiation is involved), so the
same analytic-exactness argument used for Steps 1-3 does not apply, and
this environment cannot run MOOSE to produce real reference numbers
instead. What can be said with confidence, qualitatively:

- The right-boundary surface temperature should land strictly BETWEEN
  300 K and 500 K in every case in this exercise — if it is outside that
  range, something is wrong.
- A LARGER heat-transfer coefficient should pull the surface temperature
  CLOSER to 300 K (more effective cooling holds the surface nearer the
  environment's temperature).
- Comparing Substep 1 (convection) against Substep 3 (radiation) at this
  exercise's temperatures, neither mechanism should be obviously
  negligible — if one comes out many orders of magnitude smaller than the
  other, double-check the chosen emissivity and heat-transfer-coefficient
  values before concluding radiation truly doesn't matter here.

!content pagination previous=tutorials/training/fundamentals/step05.md next=tutorials/training/fundamentals/step06.md
