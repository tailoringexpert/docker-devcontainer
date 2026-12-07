ARG TAILORINGEXPERT_MAVEN_VERSION=3.9-eclipse-25
FROM ghcr.io/tailoringexpert/maven:${TAILORINGEXPERT_MAVEN_VERSION}

ARG USER=developer
ARG USER_HOME_DIR="/home/$USER"
ARG NODE_VERSION=lts

ENV PATH="${PATH}:${USER_HOME_DIR}/bin"

RUN \
    apt-get update && apt-get install -y --no-install-recommends curl ca-certificates gnupg && \
    mkdir -p -m 755 /etc/apt/keyrings && \
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
    chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null && \
    curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends sudo vim less dos2unix nodejs pinentry-curses graphviz git-flow git-lfs gh && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/*

RUN \
    useradd -m -s /bin/bash $USER && \
    passwd -d $USER && \
    echo "$USER ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USER && \
    chmod 0440 /etc/sudoers.d/$USER

# GNUPGHOME erst NACH den root/apt-Befehlen setzen!
#ENV GNUPGHOME=${USER_HOME_DIR}/.gnupg-local

COPY --chown=$USER:$USER ./home/developer/ $USER_HOME_DIR

RUN \
    chmod a+x $USER_HOME_DIR/bin/*.sh && \
    #mkdir -p $USER_HOME_DIR/workspace/.vscode $USER_HOME_DIR/.m2 "$USER_HOME_DIR/.gnupg-local" && \
    #printf "allow-loopback-pinentry\n" > "$USER_HOME_DIR/.gnupg-local/gpg-agent.conf" && \
    #printf "pinentry-mode loopback\n" > "$USER_HOME_DIR/.gnupg-local/gpg.conf" && \
    #chmod 700 "$USER_HOME_DIR/.gnupg-local" && \
    #chmod 600 "$USER_HOME_DIR/.gnupg-local/gpg-agent.conf" "$USER_HOME_DIR/.gnupg-local/gpg.conf" && \
    #echo "export GPG_TTY=\$(tty)" >> "$USER_HOME_DIR/.bashrc" && \
    #echo "export GNUPGHOME=$USER_HOME_DIR/.gnupg-local" >> "$USER_HOME_DIR/.bashrc" && \
    #echo "export GNUPGHOME=$USER_HOME_DIR/.gnupg-local" >> "$USER_HOME_DIR/.profile" && \
    chown -R $USER:$USER $USER_HOME_DIR	

VOLUME \
    $USER_HOME_DIR/workspace \
    $USER_HOME_DIR/.m2

USER $USER
RUN \
    git config --global credential.helper store
