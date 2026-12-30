# First OpenFOAM mesh: a rectangular channel

This case uses `blockMesh` to create one structured hexahedral block. The
channel is 1 m long, 0.2 m high, and 0.1 m deep, split into 40 x 8 x 4 cells.
Its boundary is divided into `inlet`, `outlet`, and `walls` patches.

From the repository root, in a terminal where OpenFOAM is available:

```sh
blockMesh -case mesh-tests/channel
checkMesh -case mesh-tests/channel
paraFoam -case mesh-tests/channel
```

In ParaView, click **Apply** to load the case. To see the grid lines, set
**Representation** to **Surface With Edges**. The reader's patch/region
selection lets you display the inlet, outlet, and walls individually.

`blockMesh` writes the generated mesh under `constant/polyMesh`; those files
are ignored by Git. The case dictionaries and this guide are kept in Git.
