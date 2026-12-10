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

## Reference solutions (Substeps 3 and 4, radiative boundary)

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution_radiation.i caption=Reference Step 5 solution with a radiative boundary only (Substep 3).

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution_combined.i caption=Reference Step 5 solution with convective and radiative boundaries together (Substep 4).

## Reference values

This exercise's checks now use real reference values, found by solving
the reduced one-variable energy balance at the boundary directly (see
`gold/PROVENANCE.md` for the full derivation) -- despite the radiative
`T^4` nonlinearity, this specific problem (no source, one fixed boundary)
reduces to a single solvable equation, the same way Step 2's own
exactness argument already applies to its own no-source case. MOOSE output
for the three reference inputs agrees with the values below.

| Case | Surface temperature | Heat flux (W/m^2) |
| - | -: | -: |
| Substep 1 (h=50) | 433.3333 K | 6666.6667 |
| Substep 2, low (h=10) | 481.8182 K | 1818.1818 |
| Substep 2, high (h=200) | 366.6667 K | 13333.3333 |
| Substep 3 (radiative, eps=0.8) | 479.6617 K | 2033.8339 |
| Substep 4 (combined) | 425.8383 K | 7416.1710 |

A few qualitative patterns worth confirming your own results also show:

- Every surface temperature above lands strictly BETWEEN 300 K and 500 K
  -- if yours is outside that range, something is wrong.
- A LARGER heat-transfer coefficient pulls the surface temperature
  CLOSER to 300 K (compare Substep 2's low and high cases) -- more
  effective cooling holds the surface nearer the environment's
  temperature.
- At this exercise's temperatures, radiation (Substep 3) is NOT
  negligible compared to convection (Substep 1) -- its heat flux is
  smaller here, but not by orders of magnitude, which is the whole point
  of choosing a 500 K hot end rather than a room-temperature one.

!content pagination previous=tutorials/training/fundamentals/step05.md next=tutorials/training/fundamentals/step06.md
