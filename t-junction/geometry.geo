SetFactory("OpenCASCADE");

D = 0.05;
R = D / 2;
mainInletLength = 6 * D;
mainOutletLength = 6 * D;
branchInletLength = 6 * D;
targetSize = D / 8;
tol = D * 1e-5;

mainPipe = newv;
Cylinder(mainPipe) = {
  -mainInletLength, 0, 0,
  mainInletLength + mainOutletLength, 0, 0,
  R
};

branchPipe = newv;
Cylinder(branchPipe) = {
  0, 0, 0,
  0, branchInletLength, 0,
  R
};

fluid[] = BooleanUnion{ Volume{mainPipe}; Delete; }{ Volume{branchPipe}; Delete; };
allBoundary[] = Boundary{ Volume{fluid[]}; };

mainInlet[] = Surface In BoundingBox{
  -mainInletLength - tol, -R - tol, -R - tol,
  -mainInletLength + tol,  R + tol,  R + tol
};
mainOutlet[] = Surface In BoundingBox{
  mainOutletLength - tol, -R - tol, -R - tol,
  mainOutletLength + tol,  R + tol,  R + tol
};
branchInlet[] = Surface In BoundingBox{
  -R - tol, branchInletLength - tol, -R - tol,
   R + tol, branchInletLength + tol,  R + tol
};

walls[] = allBoundary[];
walls[] -= mainInlet[];
walls[] -= mainOutlet[];
walls[] -= branchInlet[];

Physical Volume("fluid") = {fluid[]};
Physical Surface("mainInlet") = {mainInlet[]};
Physical Surface("branchInlet") = {branchInlet[]};
Physical Surface("outlet") = {mainOutlet[]};
Physical Surface("walls") = {walls[]};

Mesh.MeshSizeMin = targetSize;
Mesh.MeshSizeMax = targetSize;
Mesh.MshFileVersion = 2.2;
Mesh.Binary = 0;
