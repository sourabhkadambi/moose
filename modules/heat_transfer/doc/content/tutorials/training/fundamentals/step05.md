# Step 5: Convection and Radiation

[Return to the heat-transfer training roadmap](tutorials/training/fundamentals/index.md).

## Learning objectives

After completing this exercise, you should be able to:

- apply convective and radiative surface conditions;
- evaluate surface heat losses; and
- compare convection-dominated and radiation-dominated regimes.

## A note on this exercise's checks

Despite radiation's nonlinear `T^4` dependence, this problem reduces to a
single nonlinear equation in one unknown, the right-boundary surface
temperature, because there is no volumetric source and the left boundary is a
fixed value. The expected values were found by solving that equation, and
they agree with MOOSE output for the reference inputs. The equation is the
energy balance at the surface, where the heat conducted to the surface equals
the heat leaving by convection and radiation:

!equation
k\frac{T_{left}-T_s}{L}=h\left(T_s-T_\infty\right)+\varepsilon\sigma\left(T_s^4-T_\infty^4\right).

Here $T_s$ is the surface temperature, and the temperature in the bar is the
straight line from $T_{left}$ to $T_s$.

## Starting input

The bar's left boundary is held at 500 K — hot enough that radiative
losses (which scale with the FOURTH power of absolute temperature) become
significant later in this exercise, not just a minor correction. The right
boundary has no condition yet.

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_start.i caption=Starting input file for Step 5.

## See parameters available for the required object

The missing object is a `ConvectiveHeatFluxBC` in the `[BCs]` system.
Substep 3 uses a second object, `FunctionRadiativeBC`.

!syntax parameters /BCs/ConvectiveHeatFluxBC heading='ConvectiveHeatFluxBC parameters' heading-level=3

!syntax parameters /BCs/FunctionRadiativeBC heading='FunctionRadiativeBC parameters' heading-level=3

## Guided exercise

Each substep has one check. The hint can be opened at any time. The solution for
a substep opens after its check is passed.

!training sequence id=heat-transfer-step05 title='Step 5 progress' completion=heat-transfer-step05-complete next=step06.html next_label='Continue to Step 6'

!training! substep id=step05-substep-1 title='Add a convective boundary' requires='heat-transfer-step05-substep01'

Add a convective boundary condition at the right boundary, exchanging heat
with a 300 K environment at a heat-transfer coefficient of 50 W/m^2-K. Before
running, predict whether the resulting right-boundary surface temperature
will be closer to 300 K (the environment) or 500 K (the hot end).

Run your modified input and upload the resulting CSV file.

!style! class=moose-training-hint

#### Physics

A convective boundary loses heat at the rate `h * (T_surface - T_infinity)`.
In steady state that equals the heat conducted to the surface from the hot
end, `k * (T_hot - T_surface) / L`.

#### MOOSE system

The object is a `ConvectiveHeatFluxBC` in the `[BCs]` block. It needs the
variable, the boundary, `T_infinity` and `heat_transfer_coefficient`.

!style-end!

!training csv-check id=heat-transfer-step05-substep01 gold=modules/heat_transfer/tutorials/training/fundamentals/step05/gold/step05_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution.i caption=Reference Step 5 solution (convective boundary).

The surface temperature is 433.3333 K, and the surface loses 6666.67 W/m^2.
The profile is 500, 483.3333, 466.6667, 450, 433.3333.

!style-end!

!training-end!

!training! substep id=step05-substep-2 title='Vary the heat-transfer coefficient' requires='heat-transfer-step05-substep02'

Make two more copies: one with a much smaller heat-transfer coefficient of
10, and one with a much larger one of 200. Compare the resulting surface
temperature and the heat flux the surface sheds in each case. They do not
move in the same direction.

Upload the CSV file of the case with a coefficient of 200.

!style! class=moose-training-hint

A larger heat-transfer coefficient pulls the surface temperature toward the
temperature of the surroundings.

!style-end!

!training csv-check id=heat-transfer-step05-substep02 gold=modules/heat_transfer/tutorials/training/fundamentals/step05/gold/step05_h200_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

| Heat-transfer coefficient | Surface temperature | Heat flux (W/m^2) |
| -: | -: | -: |
| 10 | 481.8182 | 1818.18 |
| 50 | 433.3333 | 6666.67 |
| 200 | 366.6667 | 13333.33 |

Stronger convection lowers the surface temperature and raises the heat loss.

!style-end!

!training-end!

!training! substep id=step05-substep-3 title='Add radiation and compare regimes' requires='heat-transfer-step05-substep03'

Replace the convective boundary condition with a radiative one
(`FunctionRadiativeBC`, which takes an `emissivity_function` and the
temperature of the surroundings, `Tinfinity`), exchanging heat with the same
300 K environment at a surface emissivity of 0.8. Compare its surface
temperature and heat loss against your baseline convective case (Substep 1).

Upload the CSV file of this run.

!style! class=moose-training-hint

A radiative boundary loses heat at the rate
`emissivity * sigma * (T_surface^4 - T_infinity^4)`. In `FunctionRadiativeBC`,
`emissivity_function` accepts a plain number.

!style-end!

!training csv-check id=heat-transfer-step05-substep03 gold=modules/heat_transfer/tutorials/training/fundamentals/step05/gold/step05_solution_radiation_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution_radiation.i caption=Reference Step 5 solution with a radiative boundary only.

The surface temperature is 479.6617 K, and the surface loses 2033.83 W/m^2.
That is less than the convective case of Substep 1 loses, but not by orders
of magnitude, because the bar is well above room temperature.

!style-end!

!training-end!

!training! substep id=step05-substep-4 title='Combined convection and radiation' requires='heat-transfer-step05-substep04'

Most real surfaces lose heat through both mechanisms at once. Add both the
convective boundary condition (Substep 1 parameters) and the radiative one
(Substep 3 parameters) to the same boundary, and record the resulting
five-point temperature profile.

Upload the CSV file of this run.

!style! class=moose-training-hint

Two boundary conditions can act on the same boundary. Their heat losses add.

!style-end!

!training csv-check id=heat-transfer-step05-substep04 gold=modules/heat_transfer/tutorials/training/fundamentals/step05/gold/step05_solution_combined_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8

!style! class=moose-training-solution

!listing modules/heat_transfer/tutorials/training/fundamentals/step05/step05_solution_combined.i caption=Reference Step 5 solution with convective and radiative boundaries together.

The profile is 500, 481.4596, 462.9191, 444.3787, 425.8383. The surface
loses 7416.17 W/m^2 in total.

!style-end!

!training-end!

!content pagination previous=tutorials/training/fundamentals/step04.md next=tutorials/training/fundamentals/step06.md
