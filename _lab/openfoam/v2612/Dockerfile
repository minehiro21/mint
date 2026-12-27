# syntax=docker/dockerfile:1
FROM ubuntu:26.04 AS base
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential cmake flex libfl-dev libreadline-dev zlib1g-dev \
    openmpi-bin libopenmpi-dev \
    libfftw3-dev libscotch-dev libptscotch-dev libboost-dev libboost-thread-dev \
    libcgal-dev libgmp-dev libmpfr-dev ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

FROM base AS src
RUN mkdir /src && cd /src \
    && curl -fL --retry 3 -o OpenFOAM-v2612.tgz \
       https://sourceforge.net/projects/openfoam/files/v2612/OpenFOAM-v2612.tgz/download \
    && echo "f65db3f943766dcad1387a153d524e2c  OpenFOAM-v2612.tgz" | md5sum -c -

FROM base AS build
ARG JOBS=4
COPY cgroup-check.sh compile.sh /scripts/
RUN --mount=type=bind,from=src,source=/src,target=/src \
    --mount=type=cache,id=of2612-tree,target=/opt/OpenFOAM/OpenFOAM-v2612 \
    JOBS=$JOBS bash /scripts/compile.sh
# cache mountはイメージに残らないので、中間物(build/)を除いてコピーする
RUN --mount=type=cache,id=of2612-tree,target=/cache \
    mkdir -p /opt/OpenFOAM/OpenFOAM-v2612 \
    && tar -C /cache --exclude=./build -cf - . | tar -C /opt/OpenFOAM/OpenFOAM-v2612 -xf -

FROM base
COPY --from=build /opt/OpenFOAM /opt/OpenFOAM
COPY --chmod=755 entrypoint.sh /usr/local/bin/of-entrypoint
RUN echo 'source /opt/OpenFOAM/OpenFOAM-v2612/etc/bashrc' >> /etc/bash.bashrc
ENTRYPOINT ["/usr/local/bin/of-entrypoint"]
CMD ["bash"]
