FROM ubuntu:26.04 AS root

## for apt to be noninteractive
ENV DEBIAN_FRONTEND=noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN=true

# Tools Therion runs at compile time. The shared libraries the therion binary
# links against are installed in the final stage, from the list the compiling
# stage derives, so their versioned package names never need hard-coding.
RUN \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        texlive-binaries \
        texlive-metapost \
        texlive-lang-czechslovak \
        texlive-lang-cyrillic \
        ca-certificates \
        ghostscript \
        imagemagick \
        survex && \
    for p in /etc/ImageMagick-*/policy.xml; do sed -i '/pattern="PDF"/d' "$p"; done && \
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

# Flags follow upstream Therion's Ubuntu GCC CI jobs (therion/.github/workflows/cmake.yml).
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

# Work out which packages provide the libraries therion links against.
# dpkg may record a file under /lib or /usr/lib (usrmerge), so try both.
RUN \
    ldd /usr/local/bin/therion | awk '/=> \// { print $3 }' | while read -r lib; do \
        real=$(realpath "$lib"); \
        dpkg -S "$real" 2>/dev/null || dpkg -S "${real#/usr}" 2>/dev/null || dpkg -S "$lib" 2>/dev/null \
            || echo "warning: no package owns $lib" >&2; \
    done | cut -d: -f1 | sort -u > /runtime-packages && \
    echo "Runtime packages:" && cat /runtime-packages

FROM root
COPY --from=compiling /runtime-packages /tmp/runtime-packages
RUN \
    apt-get update && \
    xargs -a /tmp/runtime-packages apt-get install -y --no-install-recommends && \
    rm -rf /var/lib/apt/lists/* /tmp/runtime-packages
COPY --from=compiling /usr/local/bin/therion /usr/local/bin
# Fail the image build if anything is still missing.
RUN therion --version
ENTRYPOINT ["/usr/local/bin/therion"]
