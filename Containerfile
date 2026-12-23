FROM quay.io/fedora/fedora-minimal:45

ARG USER_NAME='agent'
ARG USER_ID='1000'

ARG GROUP_NAME='agent'
ARG GROUP_ID='1000'

ARG HOME="/home/${USER_NAME}"

RUN --mount=type=tmpfs,target='/tmp' \
    --mount=type=tmpfs,target='/var/tmp' \
    --mount=type=tmpfs,target='/var/cache' <<EOF
  set -euo pipefail
  microdnf upgrade --assumeyes --setopt=install_weak_deps=0
  microdnf install --assumeyes --setopt=install_weak_deps=0 \
    bat \
    fd-find \
    file \
    git \
    glibc-all-langpacks \
    java-25-openjdk-headless \
    ripgrep \
    tree \
    which
  microdnf clean all
  passwd --delete root
  usermod --expiredate 1 root
  mkdir --parents --verbose "${HOME}"
  cp --recursive --verbose '/etc/skel/.' "${HOME}"
  chown --recursive --verbose "${USER_ID}:${GROUP_ID}" "${HOME}"
  groupadd --gid "${GROUP_ID}" "${GROUP_NAME}"
  useradd --uid "${USER_ID}" --gid "${GROUP_ID}" --home "${HOME}" "${USER_NAME}"
  mkdir --parents '/opt/atc/jars'
  chown --recursive --verbose "${USER_NAME}:${GROUP_NAME}" '/opt/atc'
EOF

USER "${USER_NAME}"

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    ATC_INSTALL_DIR='/opt/atc/bin' \
    ATC_CACHE_DIR='/opt/atc/jars' \
    ATC_CHECK_UPDATES=0 \
    PATH="${PATH}:/opt/atc/bin:${HOME}/.local/bin"

RUN --mount=type=tmpfs,target='/tmp' \
    --mount=type=tmpfs,target='/var/tmp' \
    --mount=type=tmpfs,target='/var/cache' <<EOF
  set -euo pipefail
  cd "${HOME}"
  curl --proto '=https' --fail --location --max-redirs 1 'https://raw.githubusercontent.com/lampepfl/atc/refs/heads/main/atc' -o atc
  chmod +x atc
  ./atc setup
  rm atc
  atc rebuild-cache
EOF
