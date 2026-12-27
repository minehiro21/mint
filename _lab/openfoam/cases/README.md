# OpenFOAM cases

This directory is bind-mounted into the container at
`/home/openfoam/workingDir`.

Keep original case inputs and generated results here so they survive
container removal. Large generated meshes and result fields should
normally remain untracked; see the parent `.gitignore`.

The first exercise will use the official cavity-flow tutorial after
checking the actual tutorial path exposed by the selected image.
