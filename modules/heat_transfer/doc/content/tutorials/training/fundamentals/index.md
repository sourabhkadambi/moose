# Heat Transfer Self-Guided Training

[Return to all self-guided training](tutorials/training/index.md).

!media media/training/heat_transfer_training_contour.png style=width:100%;max-width:500px;display:block;margin-left:auto;margin-right:auto; caption=Heat Transfer: steady 1D conduction, the common foundation's Step 1 baseline (300-400 K).

This roadmap supports both sequential study and direct access to an individual
exercise. The suggested prerequisites identify useful background but do not
lock any page.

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

This track emphasizes numerical verification and convergence analysis --
input-file-based exercises only, no C++ development. Learners may enter
the track directly if they already have the recommended background.

| Exercise | Primary topic | Suggested prerequisite | Status |
| - | - | - | - |
| [G1: Transient Conduction with an Analytic Solution](tutorials/training/fundamentals/g01_analytic_transient.md) | Error relative to an analytic transient solution | Step 4 | Available (draft) |
| [G2: Mesh and Element-Order Convergence](tutorials/training/fundamentals/g02_convergence.md) | Spatial convergence and observed order of accuracy | G1 | Available (draft) |
| [G3: Method of Manufactured Solutions](tutorials/training/fundamentals/g03_mms.md) | Formal code verification using MMS | G2 | Available (draft) |
| [G4: Global Energy Balance Verification](tutorials/training/fundamentals/g04_conservation.md) | Conservation as a structural, mesh-independent sanity check | G2 or G3 | Available (draft) |

!training progress id=heat-transfer-graduate title='Graduate track progress' items='heat-transfer-g01-complete heat-transfer-g02-complete heat-transfer-g03-complete heat-transfer-g04-complete'

## Professional track

This track emphasizes engineering workflows, standardized benchmarks, nuclear
applications, and quality-assurance evidence. Experienced users may select an
individual exercise without completing the common sequence.

| Exercise | Primary topic | Suggested prerequisite | Status |
| - | - | - | - |
| [P1: Composite Multilayer Wall](tutorials/training/fundamentals/p01_composite_wall.md) | Multiple materials, interfaces, and thermal resistance | Step 1 | Available (draft) |
| [P2: NAFEMS T3 Transient-Conduction Benchmark](tutorials/training/fundamentals/p02_nafems_t3.md) | Standardized benchmark and mesh sensitivity | Step 4 | Available (draft) |
| [P3: Convection and Radiation Benchmark](tutorials/training/fundamentals/p03_convection_radiation.md) | Engineering surface boundary conditions | Step 5 | Available (draft) |
| [P4: Fuel Pellet–Gap–Cladding Heat Transfer](tutorials/training/fundamentals/p04_fuel_rod_gap.md) | Axisymmetric fuel geometry and gap resistance | P1 and Step 5 | Planned |
| [P5: Heat-Transfer QA and Verification](tutorials/training/fundamentals/p05_qa_vv.md) | Requirements, gold files, TestHarness, and CIVET evidence | Any completed professional exercise | Planned |

!training progress id=heat-transfer-professional title='Professional track progress' items='heat-transfer-p01-complete heat-transfer-p02-complete heat-transfer-p03-complete heat-transfer-p04-complete heat-transfer-p05-complete'

## Progress and direct access

Passing an exercise's final checker records that exercise in browser
`localStorage`. The percentages above are therefore browser-specific. A learner
may open any exercise directly, and completing it updates the appropriate track
without requiring earlier exercises to be marked complete.

!training progress id=heat-transfer-overall title='Heat Transfer (all tracks)' items='heat-transfer-step01-complete heat-transfer-step02-complete heat-transfer-step03-complete heat-transfer-step04-complete heat-transfer-step05-complete heat-transfer-step06-complete heat-transfer-g01-complete heat-transfer-g02-complete heat-transfer-g03-complete heat-transfer-g04-complete heat-transfer-p01-complete heat-transfer-p02-complete heat-transfer-p03-complete heat-transfer-p04-complete heat-transfer-p05-complete'

An exercise marked **Available (draft)** is fully interactive, with real
numeric or CSV validation, but its expected answers were derived
analytically rather than confirmed against an actual MOOSE run at the time
it was added. See that exercise's hints-and-solutions page for the specific
derivation and a note on what to check if a real run disagrees with it.

An exercise marked **Available (scaffold)** (none currently, though this
status may appear again as new exercises are added) has real content,
real starting input files, and a real guided sequence, but its checks
accept only the shared development unlock code rather than validating a
specific answer — this is reserved for cases where no analytic shortcut
is available at all, not even an unconfirmed one. Steps 4-6 initially
carried this status, since their underlying physics is transient or
materially nonlinear; each was later found to have a tractable analytic
or numerical approach after all (an independent transient solver for
Step 4, and closed-form reductions for Steps 5-6 — see each exercise's
`gold/PROVENANCE.md`), so all three are now marked "draft" instead.
Every check in this module, draft or otherwise, still accepts the shared
development unlock code as a fallback alongside its real answer.
