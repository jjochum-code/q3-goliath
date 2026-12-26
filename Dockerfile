# Builds the Goliath game code (QVMs) and packs it into goliath.pk3:
#   docker build --output type=local,dest=dist .
# dist/goliath/ is then the mod folder, ready to sit next to baseq3.

ARG BUILD_IMAGE=docker.io/library/debian:trixie@sha256:db311a288aef4e4e0a3c2c1de9a948150774c7a16ac449fc117c899faff8902c

# The game code is ioquake3's, from this commit, with goliath.patch applied.
# To update, change the commit and the checksum of its source archive
# together, and refresh the patch.
ARG IOQ3_COMMIT=52088b9eae247d8e321c8dc1fb49a879652854f9

FROM scratch AS source
ARG IOQ3_COMMIT
ADD --checksum=sha256:865d50e632a4d30366c465da96cfcf9067fe2d2abca6496f51b000197378bf85 \
    https://github.com/ioquake/ioq3/archive/${IOQ3_COMMIT}.tar.gz /ioq3.tar.gz

FROM ${BUILD_IMAGE} AS build
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc libc6-dev cmake make patch python3 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=source /ioq3.tar.gz /tmp/
COPY goliath.patch /tmp/
RUN mkdir /ioq3 && tar -xzf /tmp/ioq3.tar.gz -C /ioq3 --strip-components=1 && \
    patch -d /ioq3 -p1 --forward < /tmp/goliath.patch && \
    cmake -S /ioq3 -B /build -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SERVER=OFF -DBUILD_CLIENT=OFF -DBUILD_GAME_LIBRARIES=OFF \
        -DBUILD_RENDERER_GL1=OFF -DBUILD_RENDERER_GL2=OFF && \
    cmake --build /build -j "$(nproc)"

# Only the game and client code change; the menus stay the game's own.
COPY pk3/ /pk3/
COPY config/ /out/goliath/
RUN mkdir -p /pk3/vm && \
    cp /build/Release/baseq3/vm/qagame.qvm /build/Release/baseq3/vm/cgame.qvm /pk3/vm/ && \
    cd /pk3 && python3 -m zipfile -c /out/goliath/goliath.pk3 vm scripts && \
    python3 -m zipfile -l /out/goliath/goliath.pk3

FROM scratch
COPY --from=build /out/ /
