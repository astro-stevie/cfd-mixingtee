SetFactory("OpenCASCADE");
D = 0.05;
R = D / 2;
L = 6 * D;
e = 0.2 * D;   // extra length at every pipe end

Cylinder(1) = {-L - e, 0, 0,  2 * L + 2 * e, 0, 0,  R};
Cylinder(2) = {0, 0, 0,  0, L + e, 0,  R};
v() = BooleanUnion{ Volume{1}; Delete; }{ Volume{2}; Delete; };

Physical Surface("walls") = {Boundary{ Volume{v()}; }};

Mesh.MeshSizeMax = D / 8;
Mesh.MeshSizeFromCurvature = 60;
Mesh.StlOneSolidBySurface = 2;
Mesh.Binary = 0;