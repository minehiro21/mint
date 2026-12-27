# OpenFOAM CFD Lab

A reproducible learning environment for OpenFOAM on Ubuntu x86_64.

## Hardware target

- CPU: AMD Ryzen 5 5625U (6 cores / 12 threads)
- Memory: 16 GB dual-channel
- Initial container budget: 4 CPU cores and 8 GB RAM
- Visualization: ParaView installed on the Ubuntu host

These are conservative starting limits, not performance benchmarks.
Increase them only after checking host memory pressure and solver behavior.

## Why this image?

This lab uses the OpenCFD-maintained `opencfd/openfoam-default:2512`
image. It includes the OpenFOAM runtime, source/development tools and
tutorials. The image is version-pinned instead of using `latest` so
that the environment is reproducible.

OpenFOAM v2612 was announced in December 2026, but the OpenCFD Docker
Hub tags checked on 2026-12-27 showed 2512 as the newest available
`openfoam-default` tag. Revisit the image tag when a 2612 image appears.

## Host prerequisites

Install Docker Engine and the Docker Compose plugin on Ubuntu before using
this lab. Follow the official instructions:
https://docs.docker.com/engine/install/ubuntu/

For non-root Docker commands, the user can be added to the `docker` group.
This grants root-equivalent privileges on the host; understand the security
implication before enabling it:
https://docs.docker.com/engine/install/linux-postinstall/

## Setup

From the repository root:

```bash
cd _lab/openfoam
printf 'LOCAL_UID=%s\nLOCAL_GID=%s\n' "$(id -u)" "$(id -g)" > .env
docker compose config --quiet
docker compose pull
docker compose run --rm openfoam bash
```

Inside the container, verify the installation:

```bash
foamVersion
foamRun -help
printf 'FOAM_TUTORIALS=%s\n' "$FOAM_TUTORIALS"
```

The first pull downloads the image. Case files are stored in
`_lab/openfoam/cases` on the host and remain after the container exits.

Exit the container with `exit`.

## Resource limits

The Compose service initially limits the container to 4 CPU cores and
8 GB RAM. The host has 16 GB RAM, so this leaves memory for Ubuntu,
ParaView and other applications. The initial exercise should use a
small tutorial mesh.

## Notes

- The container is disposable; case data is persisted through the bind mount.
- The image runs on the host Linux kernel; Docker is not a full virtual machine.
- ParaView is intentionally kept on the Ubuntu host to avoid GUI/display
  integration inside the container.
- Do not commit `.env`, large result directories, or generated processor
  directories.

## References

- OpenCFD Docker images: https://hub.docker.com/u/opencfd
- OpenCFD default image: https://hub.docker.com/r/opencfd/openfoam-default
- OpenCFD default image tags: https://hub.docker.com/r/opencfd/openfoam-default/tags
- OpenFOAM v2612 release: https://www.openfoam.com/news/main-news/openfoam-v2612
- OpenFOAM v2512 release: https://www.openfoam.com/news/main-news/openfoam-v2512
