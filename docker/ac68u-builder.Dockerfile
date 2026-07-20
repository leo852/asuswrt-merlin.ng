FROM ubuntu:18.04

ARG DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        autoconf \
        autogen \
        automake \
        autopoint \
        bc \
        binutils-dev \
        bison \
        build-essential \
        ca-certificates \
        cmake \
        device-tree-compiler \
        docbook-xsl \
        dos2unix \
        file \
        flex \
        gawk \
        gengetopt \
        gettext \
        git \
        gperf \
        gtk-doc-tools \
        intltool \
        libc6-dev-i386 \
        libelf1:i386 \
        libglib2.0-dev \
        libltdl-dev \
        liblzo2-dev \
        libncurses5:i386 \
        libncurses5-dev \
        libssl-dev \
        libstdc++6:i386 \
        libtool-bin \
        libxml2-utils \
        libxslt1-dev \
        zlib1g:i386 \
        lzma \
        m4 \
        mtd-utils \
        patch \
        pkg-config \
        python2.7 \
        qemu-user \
        rsync \
        sharutils \
        shtool \
        texinfo \
        u-boot-tools \
        uuid-dev \
        xsltproc \
        xz-utils \
        zip \
        zlib1g-dev \
    && ln -sf /usr/bin/python2.7 /usr/local/bin/python \
    && rm -rf /var/lib/apt/lists/*
