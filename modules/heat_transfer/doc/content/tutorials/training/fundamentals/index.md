# Heat Transfer Self-Guided Training

[Return to all self-guided training](tutorials/training/index.md).


Select a track to see its exercises, then work through in order or jump to
any one. Prerequisites are suggestions, not requirements.

## Common foundation

These exercises introduce the principal components of a MOOSE heat-transfer
input and progressively add physical and numerical complexity.

| Exercise | Primary topic | Suggested prerequisite | Status |
| - | - | - | - |
| [Step 1: Steady One-Dimensional Conduction](tutorials/training/fundamentals/step01.md) | Conduction, fixed-temperature boundaries, postprocessors, and CSV validation | None | Available |
| [Step 2: Prescribed Heat Flux and Energy Balance](tutorials/training/fundamentals/step02.md) | Flux boundary conditions and heat balance | Step 1 | Available (draft) |
| [Step 3: Volumetric Heat Generation](tutorials/training/fundamentals/step03.md) | Internal heat sources and peak temperature | Step 1 | Available (draft) |
| [Step 4: Transient Heat Conduction](tutorials/training/fundamentals/step04.md) | Initial conditions, time derivatives, and time integration | Step 1 | Available (draft) |
| [Step 5: Convection and Radiation](tutorials/training/fundamentals/step05.md) | Convective and radiative surface conditions | Steps 1 and 4 | Available (draft) |
| [Step 6: Temperature-Dependent Conductivity](tutorials/training/fundamentals/step06.md) | Nonlinear materials and nonlinear solution methods | Steps 1 and 3 | Available (draft) |

!training progress id=heat-transfer-common title='Common foundation progress' items='heat-transfer-step01-complete heat-transfer-step02-complete heat-transfer-step03-complete heat-transfer-step04-complete heat-transfer-step05-complete heat-transfer-step06-complete'

## Graduate track

This track emphasizes numerical verification and convergence analysis.

| Exercise | Primary topic | Suggested prerequisite | Status |
| - | - | - | - |
| [G1: Transient Conduction with an Analytic Solution](tutorials/training/fundamentals/g01_analytic_transient.md) | Error relative to an analytic transient solution | Step 4 | Available (draft) |
| [G2: Mesh and Element-Order Convergence](tutorials/training/fundamentals/g02_convergence.md) | Spatial convergence and observed order of accuracy | G1 | Available (draft) |
| [G3: Method of Manufactured Solutions](tutorials/training/fundamentals/g03_mms.md) | Formal code verification using MMS | G2 | Available (draft) |
| [G4: Global Energy Balance Verification](tutorials/training/fundamentals/g04_conservation.md) | Conservation as a structural, mesh-independent sanity check | G2 or G3 | Available (draft) |

!training progress id=heat-transfer-graduate title='Graduate track progress' items='heat-transfer-g01-complete heat-transfer-g02-complete heat-transfer-g03-complete heat-transfer-g04-complete'

## Professional track

This track emphasizes engineering workflows, standardized benchmarks, nuclear
applications, and quality-assurance evidence.

| Exercise | Primary topic | Suggested prerequisite | Status |
| - | - | - | - |
| [P1: Composite Multilayer Wall](tutorials/training/fundamentals/p01_composite_wall.md) | Multiple materials, interfaces, and thermal resistance | Step 1 | Available (draft) |
| [P2: NAFEMS T3 Transient-Conduction Benchmark](tutorials/training/fundamentals/p02_nafems_t3.md) | Standardized benchmark and mesh sensitivity | Step 4 | Available (draft) |
| [P3: Convection and Radiation Benchmark](tutorials/training/fundamentals/p03_convection_radiation.md) | Engineering surface boundary conditions | Step 5 | Available (draft) |
| [P4: Fuel Pellet–Gap–Cladding Heat Transfer](tutorials/training/fundamentals/p04_fuel_rod_gap.md) | Axisymmetric fuel geometry and gap resistance | P1 and Step 5 | Available (draft) |
| [P5: Heat-Transfer QA and Verification](tutorials/training/fundamentals/p05_qa_vv.md) | Requirements, gold files, TestHarness, and CIVET evidence | Any completed professional exercise | Planned |

!training progress id=heat-transfer-professional title='Professional track progress' items='heat-transfer-p01-complete heat-transfer-p02-complete heat-transfer-p03-complete heat-transfer-p04-complete heat-transfer-p05-complete'

## Progress and direct access

Passing an exercise's final checker records that exercise in browser's
`localStorage`. Completing an exercise out of order still updates the
appropriate track, without requiring earlier exercises to be marked
complete first.

!training progress id=heat-transfer-overall title='Heat Transfer (all tracks)' items='heat-transfer-step01-complete heat-transfer-step02-complete heat-transfer-step03-complete heat-transfer-step04-complete heat-transfer-step05-complete heat-transfer-step06-complete heat-transfer-g01-complete heat-transfer-g02-complete heat-transfer-g03-complete heat-transfer-g04-complete heat-transfer-p01-complete heat-transfer-p02-complete heat-transfer-p03-complete heat-transfer-p04-complete heat-transfer-p05-complete'

See that exercise's hints-and-solutions page for the specific
derivation and a note on what to check if a real run disagrees with it.
