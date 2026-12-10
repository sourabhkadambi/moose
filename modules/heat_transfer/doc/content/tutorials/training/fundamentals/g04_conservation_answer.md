# G4: Hints and Solutions

[Return to the exercise](tutorials/training/fundamentals/g04_conservation.md).

## Hint 1: Why this check works regardless of mesh resolution

A standard (Galerkin) finite element discretization, built from the same
weak form the solver actually assembles, conserves the discretized
source term exactly against the discretized boundary reaction -- this is
a structural property of how the method is built, not something that
only becomes true in the limit of a fine mesh. This is directly analogous
to how a correctly-modeled structural mechanics problem's reaction forces
at its supports must exactly balance the applied loads, regardless of how
coarse or fine the mesh is.

## Hint 2: MOOSE system

`SideDiffusiveFluxIntegral` computes a side integral of
`-diffusivity * grad(variable) . n` over the specified boundary, using the
temperature gradient in the boundary elements. The residual-based heat flow
comes from three pieces: `extra_vector_tags` on the kernels, a
`TagVectorAux` that copies the tagged residual into an auxiliary variable,
and a `NodalSum` of that variable over each boundary.

## Reference values

!listing modules/heat_transfer/tutorials/training/fundamentals/g04/g04_start.i caption=G4 starting input file.

All values are MOOSE output on the 20-element mesh of the starting input.

| Substep | Problem | Heat generated | Residual-based sum | Gradient-based sum |
| - | - | -: | -: | -: |
| 1 | Sinusoidal source | 1256.6369 | -1256.6369 | 1251.4763 |
| 2 | Sinusoidal source, doubled amplitude | 2513.2738 | -2513.2738 | 2502.9525 |
| 3 | Constant source (800000) | 1600.0000 | -1600.0000 | 1520.0000 |

The residual-based sum matches the generated heat to the precision of the
solve, on every mesh. The gradient-based sum only approaches it as the mesh
is refined. For the sinusoidal source it is 1236.08, 1251.48 and 1255.35 on
10, 20 and 40 elements. For the constant source it is 1440 on 10 elements
and 1520 on 20.

`heat_generated` is itself evaluated with the element quadrature rule. For
the sinusoidal source it is 1256.6369 on this mesh, against an exact
integral of 1256.6371.

## If your numbers don't match

- The residual-based values are negative, because heat leaves the domain at
  both boundaries. The checks ask for the magnitude of the sum.
- If the residual-based sum does not match `heat_generated`, check that both
  kernels list the tag in `extra_vector_tags` and that `[Problem]` declares
  it in `extra_tag_vectors`.

!content pagination previous=tutorials/training/fundamentals/g04_conservation.md next=tutorials/training/fundamentals/index.md
