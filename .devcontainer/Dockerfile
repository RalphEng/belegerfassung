# belegerfassung Devcontainer
# Base: Microsoft devcontainer Ubuntu 24.04.
# Java 21 + Maven 3.9.9 kommen via devcontainer-feature (SDKMan-basiert, siehe devcontainer.json).
# Node 22 via fnm für das React-Frontend; uv für Python-Tooling (post_install.py, ast-grep).
ARG UV_VERSION=0.10.0
FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG TZ
ENV TZ="$TZ"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# System-Pakete: CLI-Tools, Build-Tools, Netzwerk-Utilities (inkl. netcat), PostgreSQL-Client
RUN apt-get update && apt-get install -y --no-install-recommends \
    bubblewrap \
    socat \
    fd-find \
    ripgrep \
    tmux \
    zsh \
    build-essential \
    jq \
    nano \
    unzip \
    vim \
    dnsutils \
    iproute2 \
    netcat-openbsd \
    postgresql-client \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# git-delta (schönere git diffs)
ARG GIT_DELTA_VERSION=0.18.2
RUN ARCH=$(dpkg --print-architecture) && \
    curl -fsSL "https://github.com/dandavison/delta/releases/download/${GIT_DELTA_VERSION}/git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb" -o /tmp/git-delta.deb && \
    dpkg -i /tmp/git-delta.deb && \
    rm /tmp/git-delta.deb

# uv (Python package manager) + uvx (uv tool run) — beide nötig:
# browser-use ruft intern `uvx` auf, um seinen Browser zu installieren.
COPY --from=uv /uv /usr/local/bin/uv
COPY --from=uv /uvx /usr/local/bin/uvx

# fzf mit shell integration
ARG FZF_VERSION=0.67.0
RUN ARCH=$(dpkg --print-architecture) && \
    case "${ARCH}" in \
      amd64) FZF_ARCH="linux_amd64" ;; \
      arm64) FZF_ARCH="linux_arm64" ;; \
      *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
    esac && \
    curl -fsSL "https://github.com/junegunn/fzf/releases/download/v${FZF_VERSION}/fzf-${FZF_VERSION}-${FZF_ARCH}.tar.gz" | tar -xz -C /usr/local/bin

# Browser-Laufzeit (WSLg) für Playwright + browser-use.
# Google Chrome (nur amd64; arm64 nutzt den Playwright-eigenen Browser). Das .deb
# zieht via apt die geteilten Render-Libs nach, die auch Playwrights Chromium braucht
# (auf Ubuntu 24.04 robuster als eine fest verdrahtete lib*-Liste wegen der t64-Umbenennung).
RUN ARCH="$(dpkg --print-architecture)"; \
    if [ "$ARCH" = "amd64" ]; then \
      curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o /tmp/chrome.deb \
      && apt-get update \
      && apt-get install -y --no-install-recommends /tmp/chrome.deb \
      && rm /tmp/chrome.deb \
      && apt-get clean && rm -rf /var/lib/apt/lists/*; \
    else \
      echo "Chrome nicht verfügbar für $ARCH — Playwright/browser-use nutzen eigenen Browser"; \
    fi

# Fonts für korrekte Browser-Darstellung (DE / Emoji / CJK).
RUN apt-get update && apt-get install -y --no-install-recommends \
        fonts-liberation \
        fonts-noto-color-emoji \
        fonts-noto-cjk \
        fonts-freefont-ttf \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Verzeichnisse anlegen, Ownership für vscode-User
RUN mkdir -p /commandhistory /workspace /home/vscode/.claude /home/vscode/.m2 /opt && \
    touch /commandhistory/.bash_history && \
    touch /commandhistory/.zsh_history && \
    chown -R vscode:vscode /commandhistory /workspace /home/vscode/.claude /home/vscode/.m2 /opt

ENV DEVCONTAINER=true
ENV SHELL=/bin/zsh
ENV EDITOR=nano
ENV VISUAL=nano

WORKDIR /workspace

USER vscode

ENV PATH="/home/vscode/.local/bin:$PATH"

# Python 3.13 via uv (für post_install.py)
RUN uv python install 3.13 --default

# ast-grep (AST-basierte Code-Suche)
RUN uv tool install ast-grep-cli

# fnm + Node 22 (für React/Vite)
ARG NODE_VERSION=22
ENV FNM_DIR="/home/vscode/.fnm"
RUN curl -fsSL https://fnm.vercel.app/install | bash -s -- --install-dir "$FNM_DIR" --skip-shell && \
    export PATH="$FNM_DIR:$PATH" && \
    eval "$(fnm env)" && \
    fnm install ${NODE_VERSION} && \
    fnm default ${NODE_VERSION}

# Oh My Zsh
ARG ZSH_IN_DOCKER_VERSION=1.2.1
RUN sh -c "$(curl -fsSL https://github.com/deluan/zsh-in-docker/releases/download/v${ZSH_IN_DOCKER_VERSION}/zsh-in-docker.sh)" -- \
    -p git \
    -x

# Zsh-Config aus .devcontainer/.zshrc
COPY --chown=vscode:vscode .zshrc /home/vscode/.zshrc.custom
RUN echo 'source ~/.zshrc.custom' >> /home/vscode/.zshrc

# Post-Install-Skript
COPY --chown=vscode:vscode post_install.py /opt/post_install.py
