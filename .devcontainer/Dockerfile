ARG BASE_IMAGE=sona-stm32-base:0.1.0
# The devcontainer does not build docker/base/Dockerfile directly.
# It consumes the image tag produced by ./scripts/build-devcontainer-base.sh.
FROM ${BASE_IMAGE}

ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-client \
    && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    group_name="${USERNAME}"; \
    existing_user="$(getent passwd "${USER_UID}" | cut -d: -f1 || true)"; \
    if ! getent group "${USERNAME}" >/dev/null; then \
        if getent group "${USER_GID}" >/dev/null; then \
            group_name="$(getent group "${USER_GID}" | cut -d: -f1)"; \
        else \
            groupadd --gid "${USER_GID}" "${USERNAME}"; \
        fi; \
    fi; \
    if [ -n "${existing_user}" ] && [ "${existing_user}" != "${USERNAME}" ]; then \
        usermod --login "${USERNAME}" --move-home -d "/home/${USERNAME}" "${existing_user}"; \
    fi; \
    if ! id -u "${USERNAME}" >/dev/null 2>&1; then \
        useradd --uid "${USER_UID}" --gid "${group_name}" -m -s /bin/bash "${USERNAME}"; \
    fi; \
    mkdir -p /workspaces; \
    chown -R "${USERNAME}:${group_name}" /workspaces /home/${USERNAME}

RUN echo 'export PATH="$HOME/.local/bin:$PATH"' >> /home/${USERNAME}/.bashrc

WORKDIR /workspaces/sona-iot
