FROM quay.io/centos/centos:stream9

RUN dnf -y update \
  && dnf -y install gcc gcc-c++ make git zip unzip \
  && dnf -y clean all

ARG CMAKE_VERSION=4.2.1
RUN curl -L https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz -o /tmp/cmake.tar.gz \
  && tar --strip-components=1 -C /usr/local -xzf /tmp/cmake.tar.gz \
  && rm /tmp/cmake.tar.gz

# https://code.visualstudio.com/remote/advancedcontainers/add-nonroot-user
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=$USER_UID
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME

USER $USERNAME
