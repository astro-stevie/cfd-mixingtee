# CLAUDE.md

This file gives Claude Code (claude.ai/code) guidance for working in this repository.

## What this is

A TU Wien course project (UE 322.057, CFD of turbulent flows, WS 2026/27, group 4):
steady-state RANS simulation of passive-scalar mixing in a 90° circular T-junction,
validated against **Walker et al. (2010)**, *Steady-state RANS simulations of the
mixing in a T-junction*, Nucl. Eng. Des. 240, 2107–2115. Two water streams enter
(main inlet scalar = 1, branch inlet scalar = 0) and the scalar tracks the mixing.

The planned comparison is standard k-ε with wall functions (y⁺ 30–300) against
k-ω SST with a resolved wall layer (y⁺ ≈ 1), solved with simpleFoam in OpenFOAM
(and Fluent). Results are compared against Walker's profiles at x/D = 1, 3 and 5.3.

The repository holds no application code. It is made of OpenFOAM case directories
and Gmsh geometry scripts, written step by step as a learning exercise.

## Toolchain

- **OpenFOAM 14** (openfoam.org line) at `/opt/openfoam14`. Dictionary headers say
  `Version: 14`; keep that header style in new dictionaries.
- **Gmsh** (`/usr/bin/gmsh`), with the OpenCASCADE kernel.
- **ParaView** through `paraFoam` for inspection.

Run all commands **from the repository root** and pass the case with `-case <dir>`,
as the READMEs do.

## Layout

- `t-junction/`: the main case, currently at the meshing stage.
  - `geometry.geo`: Gmsh script that fuses two OCC cylinders into one fluid volume
    and tags the physical surfaces `mainInlet`, `branchInlet`, `outlet` and `walls`
    (volume `fluid`). The parameters at the top set the geometry and mesh size.
  - `targetConditions.json`: reference conditions taken from the Walker 2010 paper.
    These cover geometry, fluid properties, boundary conditions, the 9 published
    cases and the 3 mesh levels. The `source.notes` field records discrepancies
    found in the paper. Treat this file as the source of truth for target values.
  - `system/controlDict`: a minimal dictionary that only lets `gmshToFoam` run.
    There are no solver dictionaries yet (`fvSchemes`, `fvSolution`, `0/` fields,
    `physicalProperties`/`momentumTransport`).
  - `README.md`: the meshing workflow.
- `cluster/`: `sync.sh` (rsync push/pull of one case) and a `README.md` with the SSH
  set-up for the course server.
- `mesh-tests/channel/`: a `blockMesh` warm-up case (a rectangular channel).
  **Gitignored**, so it exists only locally.
- `cfd-project/`: reference PDFs (Walker 2009 and 2010 papers, the OECD/NEA CSNI
  report, course scripts and formula collection, the group's proposal slides
  `CFD_Project_Group4.pdf`) and `T-Junction Mixing.html`. **Gitignored**, so it
  exists only locally.
  - `main.pdf` is Walker et al. 2009 (the experiment). `walker_T-junc_2009.pdf` is
    in fact the **2010** RANS paper, which is the benchmark in use.
  - `T-Junction Mixing.html` describes an *OECD/NEA–Vattenfall* benchmark setup
    (D₂ = 140 mm, D₁ = 100 mm, Re = 1.32×10⁵). That is **not** the geometry this
    repository targets. Do not mix its numbers into the Walker case.

## Meshing workflow (t-junction)

```sh
gmsh -3 -format msh2 -o t-junction/t-junction.msh t-junction/geometry.geo
gmshToFoam -case t-junction t-junction/t-junction.msh
checkMesh -case t-junction
paraFoam -case t-junction
```

After `gmshToFoam`, every patch has type `patch`. Before running a solver, change
`walls` to type `wall` in `constant/polyMesh/boundary`.

The generated `*.msh` and `constant/polyMesh/` are gitignored and are regenerated
from `geometry.geo`. Do not edit them by hand except for the boundary-type change
above.

## Compute cluster

The project has access to a compute cluster. Use it for training and large
simulations instead of running them locally. See `cluster/README.md`.

## Current state and known gaps

- `geometry.geo` is still the **normalized pilot**: D = 1, main inlet 5D, outlet 10D,
  branch 5D, tetrahedral mesh with size D/8. It does not yet match Walker:
  D = 0.05 m, main pipe 0.6 m with the branch at its midpoint (6D up and 6D down),
  branch 0.3 m (6D). Walker used a structured hex O-grid with wall y⁺ < 10.
- Main flow runs along +x and the branch inlet sits along +y, with the origin at the
  intersection of the pipe axes.
- Fluid: water at 20 °C, ρ = 998.2 kg/m³, μ = 1.002×10⁻³ Pa·s,
  ν = 1.004×10⁻⁶ m²/s. The values come from the user, not from the paper.
- Inlets in Walker are fully developed profiles from a k-ε precursor pipe run
  (TI = 5 %, μ_t/μ = 10). The outlet has an averaged static pressure of 0. Walls
  are no-slip and adiabatic. The turbulent Schmidt number defaults to 0.9.

## Conventions

- Each case directory gets a short `README.md` with copy-pasteable commands run
  from the repository root. The READMEs say what is kept in Git and what is
  generated.
- When values come from a paper, record the source (file, page or section) and any
  discrepancy, as `targetConditions.json` does, rather than silently picking one.
- When generated mesh or output directories are added, add them to `.gitignore`.
  The top of `.gitignore` has a `# Custom` section for this. The rest of the file
  is GitHub's Python template.
