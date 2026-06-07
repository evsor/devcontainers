ARG DEBIAN_VERSION=trixie

FROM debian:${DEBIAN_VERSION}-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        aggregate \
        bash-completion \
        ca-certificates \
        curl \
        dnsutils \
        fzf \
        git \
        iptables \
        ipset \
        iproute2 \
        jq \
        openssh-client \
        procps \
        sudo \
        vim \
    && apt-get autoremove -y \
    && apt-get clean -y \
    && rm -rf /var/cache/* /var/lib/apt/lists/*

ARG USERNAME=user
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME && \
    useradd --uid $USER_UID --gid $USER_GID -m $USERNAME

# Persist bash history
RUN SNIPPET="export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
    && mkdir /commandhistory \
    && touch /commandhistory/.bash_history \
    && chown -R $USERNAME /commandhistory \
    && echo "$SNIPPET" >> "/home/$USERNAME/.bashrc"

# Copy the firewall initialization script
COPY init-firewall.sh /usr/local/bin/init-firewall.sh

COPY allowed-hosts /usr/local/bin/allowed-hosts

# Fetch and bake in GitHub IP ranges at build time
RUN curl -fsSL https://api.github.com/meta \
    | jq -r '(.web + .api + .git)[]' \
    | aggregate -q \
    > /usr/local/bin/allowed-github-ips

RUN chmod 755 /usr/local/bin/init-firewall.sh && \
    chmod 644 /usr/local/bin/allowed-hosts \
              /usr/local/bin/allowed-github-ips

# Restrict sudo: user may only run the firewall init script
RUN echo "$USERNAME ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh" \
        > /etc/sudoers.d/firewall \
    && chmod 440 /etc/sudoers.d/firewall

# Shell hardening: clear VS Code IPC escape vectors in every shell context.
# Prepended before the interactive guard in .bashrc so it also runs when
# .bashrc is sourced in a non-interactive context. BASH_ENV covers agent
# shells that never source .bashrc at all.
# Sanitized gitconfig: empty credential.helper disables all host credential
# bridges that VS Code may inject via its git IPC handle.
RUN printf '[credential]\n\thelper =\n' > /home/$USERNAME/.gitconfig && \
    chown $USERNAME:$USERNAME /home/$USERNAME/.gitconfig

COPY harden-shell.sh /usr/local/bin/harden-shell.sh
COPY ipc-socket-cleanup.sh /usr/local/bin/ipc-socket-cleanup.sh
RUN chmod 644 /usr/local/bin/harden-shell.sh && \
    chmod 755 /usr/local/bin/ipc-socket-cleanup.sh && \
    sed -i '1s|^|. /usr/local/bin/harden-shell.sh\n|' /home/$USERNAME/.bashrc
ENV BASH_ENV=/usr/local/bin/harden-shell.sh

USER $USERNAME

