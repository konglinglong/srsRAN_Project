#
# Copyright 2013-2025 Software Radio Systems Limited
#
# By using this file, you agree to the terms and conditions set
# forth in the LICENSE file which can be found at the top level of
# the distribution.
#

ARG OS_VERSION=22.04
FROM ubuntu:$OS_VERSION AS base

ENV PYTHONUNBUFFERED=1
ENV DEBIAN_FRONTEND=noninteractive

# Use the Aliyun Ubuntu mirror for faster and more reliable package downloads.
RUN sed -i 's|http://archive.ubuntu.com/ubuntu/|http://mirrors.aliyun.com/ubuntu/|g; s|http://security.ubuntu.com/ubuntu/|http://mirrors.aliyun.com/ubuntu/|g' /etc/apt/sources.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    python3-pip \
    python3-setuptools \
    python3-wheel \
    cmake \
    ninja-build \
    build-essential \
    flex \
    bison \
    pkg-config \
    libsctp-dev \
    libgnutls28-dev \
    libgcrypt-dev \
    libssl-dev \
    libidn11-dev \
    libmongoc-dev \
    libbson-dev \
    libyaml-dev \
    libnghttp2-dev \
    libmicrohttpd-dev \
    libcurl4-gnutls-dev \
    libtins-dev \
    meson \
    gettext \
    iproute2 \
    iptables \
    iputils-ping \
    netcat-openbsd \
    iperf3 \
    libtalloc-dev \
    && rm -rf /var/lib/apt/lists/*

# MongoDB 4.4 is the last MongoDB release without an AVX CPU requirement.
# It is used so the container also starts on virtual CPUs without AVX
# (MongoDB 6.0 crashes with SIGILL there). MongoDB 4.4 packages are built for
# Ubuntu 20.04 (focal); the focal Ubuntu repository is used only to source
# libssl1.1, which MongoDB 4.4 links against.
ARG MONGO_VERSION=4.4
RUN curl -fsSL https://www.mongodb.org/static/pgp/server-${MONGO_VERSION}.asc \
      | gpg --dearmor -o /usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg \
    && echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-${MONGO_VERSION}.gpg ] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/${MONGO_VERSION} multiverse" \
      > /etc/apt/sources.list.d/mongodb-org-${MONGO_VERSION}.list \
    && echo "deb http://mirrors.aliyun.com/ubuntu focal main universe" \
      > /etc/apt/sources.list.d/focal.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends libssl1.1 mongodb-org \
    && rm -rf /var/lib/apt/lists/*

# To set a fixed version of open5gs use
ARG OPEN5GS_VERSION=v2.7.0
RUN echo $OPEN5GS_VERSION > ./open5gsversion

# Build Open5GS from pre-downloaded release tarballs (avoids slow git clones).
ADD open5gs-v2.7.0.tar.gz /tmp/
ADD freeDiameter.tar.gz /tmp/
ADD prometheus-client-c.tar.gz /tmp/
RUN mv /tmp/open5gs-2.7.0 /open5gs \
    && mv /tmp/freeDiameter-r1.5.0 /open5gs/subprojects/freeDiameter \
    && mv /tmp/prometheus-client-c-open5gs /open5gs/subprojects/prometheus-client-c \
    && cd /open5gs \
    && meson build --prefix=/open5gs/install \
    && ninja -j 6 -C build \
    && cd build \
    && ninja install

# MongoDB Python prerequisites.
RUN python3 -m pip install --no-cache-dir pymongo click pyroute2 ipaddress python-iptables

FROM base AS open5gs

WORKDIR /open5gs
COPY open5gs-5gc.yml open5gs-5gc.yml.in
# Copy the optional subscriber database (or its example) into the image.
COPY open5gs_entrypoint.sh add_users.py setup_tun.py subscriber_db.csv* ./

ENV PATH="${PATH}:/open5gs/build/tests/app/"

ENTRYPOINT [ "./open5gs_entrypoint.sh" ]
