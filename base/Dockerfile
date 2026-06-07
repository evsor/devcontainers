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

