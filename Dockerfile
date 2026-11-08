FROM ubuntu:24.04 AS root

## for apt to be noninteractive
ENV DEBIAN_FRONTEND=noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN=true

RUN \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        texlive-binaries \
        texlive-metapost \
        texlive-lang-czechslovak \
        texlive-lang-cyrillic \
        libproj25 \
        ca-certificates \
        libfmt9 \
        libshp4 \
        libmagick++-6.q16-9t64 \
        ghostscript \
        imagemagick \
        survex && \
    sed -i '/pattern="PDF"/d' /etc/ImageMagick-6/policy.xml && \
    rm -rf /var/lib/apt/lists/*

FROM root AS compiling
RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        cmake \
        g++ \
        pkg-config \
        ninja-build \
        gettext \
        tcl \
        perl \
        python3 \
        libproj-dev \
        libshp-dev \
        libfmt-dev \
        libmagick++-dev

COPY ./therion /usr/src/therion/
WORKDIR /usr/src/therion/

# Flags follow upstream's Ubuntu 24.04 CI job (.github/workflows/cmake.yml).
RUN \
    cmake -S . -B build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_COMPILE_WARNING_AS_ERROR=ON \
      -DCMAKE_CXX_FLAGS="-Wno-array-bounds -Wno-stringop-overflow" \
      -DUSE_BUNDLED_SHAPELIB=OFF \
      -DUSE_BUNDLED_CATCH2=ON \
      -DBUILD_LOCH=OFF \
      -DBUILD_THBOOK=OFF \
      -DBUILD_XTHERION=OFF

RUN \
    cmake --build build --target therion && \
    install -m 755 build/therion /usr/local/bin/therion

FROM root
COPY --from=compiling /usr/local/bin/therion /usr/local/bin
ENTRYPOINT ["/usr/local/bin/therion"]
