# Execution record

Date: 2026-12-27 (Asia/Tokyo)
Requested branch: `draft/openfoam-cfd-docker`
Repository: https://github.com/minehiro21/oss-blog

## Host preflight

- OS: Ubuntu 26.04.1 LTS (Resolute Raccoon)
- CPU: AMD Ryzen 5 5625U, 6 cores / 12 threads
- Memory reported by `free -h`: 14 GiB total, 4.7 GiB available at inspection
- Disk: root filesystem 701G total, 448G available
- Docker CLI/package: not found
- Existing Docker containers/images/volumes: could not be queried because Docker CLI is absent

## Memory and swap status check

- Read-only commands: `free -h`, `swapon --show --bytes`, `cat /proc/swaps`, `sysctl vm.swappiness`, `df -h /`
- RAM: 14 GiB total, 8.8 GiB used, 4.1 GiB free, 5.7 GiB available at the time of check.
- Swap: `/swap.img`, 4.0 GiB total, about 1.5 GiB used and 2.5 GiB free.
- `vm.swappiness`: 60.
- Root filesystem: 439 GiB free.
- No swap settings or host files were changed.

## Attempted actions

- `git clone --branch draft/openfoam-cfd-docker --single-branch https://github.com/minehiro21/oss-blog.git oss-blog`
  - Result: failed; `Could not resolve host: github.com`
  - Elapsed time: under 1 second
- The GitHub connector was then used to read the requested branch's OpenFOAM files and draft. A partial local snapshot was created under `oss-blog/`; this is not a Git clone and has no repository history.
- Docker installation commands were attempted after user approval. Every sudo operation was blocked by the execution environment with: `sudo: The "no new privileges" flag is set, which prevents sudo from running as root.`
  - Elapsed time: under 1 second
  - No Docker packages or host configuration were changed by that attempt.
- ParaView executable: not found on PATH.

## Host Docker run reported by the user

- Command: `docker compose run --rm openfoam bash -lc 'foamVersion && foamRun -help'`
- Image `opencfd/openfoam-default:2512` pull: succeeded; reported duration 1.5 seconds.
- Container creation: succeeded; reported duration 0.1 seconds.
- First OpenFOAM check: `bash: line 1: foamVersion: command not found` in `bash -lc`; because the command used `&&`, `foamRun -help` did not run.
- Retest in interactive Bash: `foamVersion` was a function and printed `WM_PROJECT_VERSION=v2512`.
- In that retest, `foamRun` was not found. This is expected for the OpenCFD v2512 line used by this image; `foamRun` belongs to the OpenFOAM Foundation modular solver workflow. The OpenCFD cavity tutorial uses `icoFoam` instead.
- Command: `docker compose run --rm openfoam bash -ic 'icoFoam -help'`
- Result: succeeded; output identified `icoFoam` as a transient solver for incompressible, laminar, Newtonian flow.
- Reported version/build: `OpenFOAM-2512 (2512)`, build `_87ed40d2-20251219`, architecture `LSB;label=32;scalar=64`.
- Container creation was reported as 0.1 seconds. Solver runtime and resource usage were not measured in this help-only check.

## Not run

## First Cavity Flow run reported by the user

- Tutorial source: `$FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity`
- Host case: `_lab/openfoam/cases/cavity`; output log: `_lab/openfoam/cases/cavity-run.log`
- `blockMesh`: succeeded; 400 cells, 882 points, 1,640 faces; shell timing real 0.022 s, user 0.014 s, sys 0.008 s.
- `icoFoam`: reached `Time = 0.5` and printed `End`; no fatal error in the captured log. Shell timing real 0.085 s, user 0.072 s, sys 0.013 s. OpenFOAM reported final `ExecutionTime = 0.06 s`.
- The log's start and finish timestamps have one-second resolution and both show `2026-12-27T02:14:28+00:00`.
- Peak memory was not captured. Compose limits are configured as 4 CPUs and 8 GB RAM; these are limits, not measured use.
- A zero-byte `cavity.foam` marker exists for ParaView. At this stage, ParaView visualization had not yet been confirmed; the later startup result is recorded below.

## Containerized ParaView preparation

- User requested ParaView through Docker Compose and reported the host session is Wayland on Ubuntu 26.04.
- Added a local Ubuntu 26.04 ParaView image definition and a Compose `visualization` profile. It installs ParaView 6.0.1, `libxcb-cursor0`, and software OpenGL support inside the image. The case directory is bind-mounted.
- Initial `docker compose --profile visualization config` parsed successfully with the original Wayland socket mounts. The sandbox printed `Failed to create stream fd: Operation not permitted` warnings.
- User-reported image build succeeded in 179.3 seconds; container creation took 0.3 seconds.
- User-reported GUI startup failed. Qt printed a C locale fallback warning, then `qt.qpa.xcb: could not connect to display` and reported that `libxcb-cursor0` is required for the xcb platform plugin. No ParaView window appeared in this attempt.
- Added UTF-8 locale and explicit `-platform wayland` startup arguments. The user retried, but Qt still selected xcb and failed to connect to DISPLAY.
- The intermediate Compose revision contained `QT_QPA_PLATFORM=wayland`, `WAYLAND_DISPLAY=wayland-0`, `XDG_RUNTIME_DIR=/run/user/1000`, a Wayland socket bind mount, and an explicit platform argument. This revision was superseded after reviewing the Qt plugin log.
- User ran an in-container diagnostic: the three environment values were present and `/run/user/1000/wayland-0` was a Unix socket. The socket mount is present; why Qt selects xcb instead of using Wayland remains unresolved.
- The Qt plugin debug log showed ParaView 6.0.1 loaded `libqxcb.so` and never attempted to load `libqwayland.so`. Kitware documents that ParaView 6.0 and earlier uses X11 on Linux and requires XWayland on a Wayland desktop.
- Switched the Compose service from native Wayland to XWayland: mount `/tmp/.X11-unix` and the host XWayland auth file read-only, set `DISPLAY`/`QT_QPA_PLATFORM=xcb`, and add `libxcb-cursor0` to the image. At inspection, the host reported `DISPLAY=:0` and an XAUTHORITY file under its runtime directory.
- Static config was checked again after the XWayland change with `docker compose --profile visualization config --quiet`; exit code was 0. The sandbox again printed `Failed to create stream fd: Operation not permitted` warnings.
- User reports that the XWayland configuration then succeeded. ParaView started from Compose on the Wayland host. Exact rebuild duration, launch duration, and resource use were not provided. Treat GUI startup as confirmed; do not claim a rendered field or saved visualization image until separately observed.

## Article draft status

- Updated `openfoam-cfd-docker-ubuntu.md` with host specs, the OpenCFD v2512 image, the Cavity run timings, the `foamRun`/`icoFoam` distinction, and the ParaView XWayland troubleshooting path.
- Peak memory was not captured. The article explicitly marks this as unmeasured.
- Current host swap availability and RAM status are recorded above. No additional swap was created.
- User selected an OpenCFD v2612 source build because the official `opencfd/openfoam-default` Docker Hub tags did not yet include 2612. Initial build plan: allow up to 12 logical CPUs, start with `Allwmake -j 4`, and enforce a 4 GiB build memory limit if the BuildKit backend supports it. No v2612 build has run yet.
- No GitHub push or merge was performed.


## OpenFOAM v2612 build (user-reported, 2026-12-27)

This section supersedes the "No v2612 build has run yet" and "No GitHub push" notes above.

- Files: `_lab/openfoam/v2612/`. System libraries on `ubuntu:26.04`; no ThirdParty.
- A first run of `build.sh` stopped before building: MemAvailable 4221 MiB, below the 4.5 GiB threshold.
- Build log: `build-20261227-163837.log` (kept on the host, not committed).
- Result: exit 0, elapsed 4661 s, `JOBS=2`. Limits: `memory.max=4294967296`, `memory.swap.max=1073741824`, CPU quota equal to 4 CPUs.
- `memory.peak=3645292544` bytes; `oom 0`, `oom_kill 0`, `oom_group_kill 0`.
- Image `openfoam-custom:2612-cpu`: ID `04275cbe089b` before the entrypoint fix, disk usage 4.08 GB, content 965 MB. The ID after the fix was not reported.
- Whether BuildKit cache from an earlier attempt was reused is not confirmed.
- First run test failed: `foamVersion: command not found`. `bashrc` parsed the container command as its own arguments. Fixed `entrypoint.sh` and layered it onto the image without recompiling.
- Cavity check: `WM_PROJECT_VERSION=v2612`, 400 cells, `Mesh OK`. Serial `icoFoam`: ExecutionTime 0.06 s, ClockTime 1 s. 4-rank scotch `icoFoam -parallel`: ExecutionTime 0.06 s; `reconstructPar` completed.

## DrivAer

- User downloaded and extracted the Wolf Dynamics coarse case. Contents, cell count and v2612 compatibility are not yet checked.

## GitHub

- Pushed to `draft/openfoam-cfd-docker` at the user's request. No merge to `main` and no Pages publish.
