FROM ubuntu:24.04

LABEL maintainer="Guillaume Poirier-Morency <guillaumepoiriermorency@gmail.com>"

# meson comes from apt: pip refuses to install into the system Python
# (PEP 668), and an unpinned pip install pulls whatever is latest.
# git and ca-certificates are needed to fetch the vsgi subproject.
RUN apt-get update && apt-get upgrade -y && apt-get install -y \
    ca-certificates                      \
    git                                  \
    glib-networking                      \
    libfcgi-dev                          \
    libglib2.0-dev                       \
    libsoup-3.0-dev                      \
    libssl-dev                           \
    meson                                \
    ninja-build                          \
    unzip                                \
    valac                                \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /valum
ADD . .

RUN meson setup --prefix=/usr --buildtype=release build && ninja -C build && meson test -C build && ninja -C build install
