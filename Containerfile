FROM node:24-trixie-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates \
    git ripgrep fd-find curl bind9-dnsutils iputils-ping openssh-client \
 && rm -rf /var/lib/apt/lists/*

ARG HOME=/home/pi
RUN useradd -m -s /bin/bash -d ${HOME} pi

USER pi
WORKDIR /work
RUN mkdir -p ${HOME}/.pi/agent/npm/node_modules \
 ${HOME}/.local/bin \
 ${HOME}/.local/cache \
 ${HOME}/.local/share \
 && printf 'prefix=%s\ncache=%s\n' \
          ${HOME}/.pi/agent/npm ${HOME}/.local/cache \
          > "$HOME/.npmrc"

ENV PATH=${HOME}/.pi/agent/npm/bin:${HOME}/.local/bin:${PATH}

RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

ENTRYPOINT ["pi"]
