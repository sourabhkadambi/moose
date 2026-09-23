# Step 1: Steady Conduction Through a Bar

## Learning objectives

After completing this exercise, you should be able to:

- identify the MOOSE variable and heat-conduction kernel;
- apply Dirichlet boundary conditions;
- use a material to specify thermal conductivity;
- run a steady simulation;
- sample the solution with postprocessors; and
- validate numerical output against expected results.

## Problem

Consider a two-dimensional bar whose steady temperature solution varies only
along the $x$ direction. The model has:

- length $L=0.1$;
- height $H=0.02$;
- thermal conductivity $k=10$;
- left temperature $T(0)=300$; and
- right temperature $T(L)=400$.

There is no volumetric heat source.

For constant thermal conductivity, the expected steady solution is linear:

!equation
T(x)=300+\frac{400-300}{0.1}x.

Notice that the value of the constant thermal conductivity does not affect this
temperature profile when there is no heat source and both boundary temperatures
are prescribed. It does, however, determine the resulting heat flux.

## Starting input

The following input contains most of the model but does not yet produce the
required temperature profile.

!listing modules/heat_transfer/tutorials/training/fundamentals/step01/step01_start.i caption=Starting input file for Step 1.

## Exercise

1. Copy `step01_start.i` to `step01_working.i`.
2. Modify the working input to impose the required condition at the right boundary.
3. Run the simulation.
4. Compare the sampled temperatures against the expected output.

## Check your result

Run your completed input and select the resulting CSV file. The checker compares
the final values of all temperature postprocessors with the reference output.

!training csv-check id=heat-transfer-step01-output gold=modules/heat_transfer/tutorials/training/fundamentals/step01/gold/step01_solution_out.csv absolute_tolerance=0.01 relative_tolerance=1e-8 reveal=answer01.html next=step02.html
