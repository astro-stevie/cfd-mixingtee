# Gmsh T-junction pilot

This pilot creates a circular, 90-degree T-junction as a single fluid volume
and meshes it with Gmsh. Dimensions are normalized by the pipe diameter:

- Diameter: `D = 1`
- Main inlet length: `5D`
- Main outlet length: `10D`
- Branch inlet length: `5D`

These are starter dimensions for learning, not dimensions from a specific
experimental benchmark. Edit the parameters at the top of `geometry.geo` to
change the geometry or mesh spacing.

Reference conditions extracted from
[`walker_T-junc_2009.pdf`](../cfd-project/walker_T-junc_2009.pdf) are recorded
in [`targetConditions.json`](./targetConditions.json). The geometry script
remains the normalized pilot geometry; it has not yet been changed to match
the paper's dimensions.

From the repository root, generate a Gmsh 2.2 ASCII mesh and import it into
OpenFOAM:

```sh
gmsh -3 -format msh2 -o t-junction/t-junction.msh t-junction/geometry.geo
gmshToFoam -case t-junction t-junction/t-junction.msh
checkMesh -case t-junction
paraFoam -case t-junction
```

In ParaView, click **Apply** and use **Surface With Edges** to inspect the
surface mesh. The named physical surfaces are `mainInlet`, `branchInlet`,
`outlet`, and `walls`. The generated `.msh` and OpenFOAM `constant/polyMesh`
files are ignored by Git; the geometry script and this guide are kept.

`gmshToFoam` imports these as named patches with the generic OpenFOAM type
`patch`. Before using the mesh in a flow solver, change the `walls` patch type
to `wall` in `constant/polyMesh/boundary`.
