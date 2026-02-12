FROM archlinux:latest

# Update and install system dependencies (A little bloat)
RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm \
    # --- Build Tools ---
    base-devel \
    cmake \
    ninja \
    pkg-config \
    clang \
    # --- Flutter & UI Requirements ---
    gtk3 \
    libappindicator-gtk3 \
    libpulse \
    libidn2 \
    glu \
    vulkan-icd-loader \
    xdotool \
    mesa-utils \
    # --- Fonts ---
    cantarell-fonts \
    ttf-roboto \
    ttf-dejavu \
    ttf-liberation \
    noto-fonts \
    # --- VS Code & Connectivity ---
    procps-ng \
    lsof \
    socat \
    openssh \
    iproute2 \
    net-tools \
    # --- Utilities ---
    git \
    # --- Languages ---
    dart \
    rustup

# Create a non-root user
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    #   && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    #   && chmod 0440 /etc/sudoers.d/$USERNAME \
    && (getent group 10 || groupadd -g 10 asus-access) && usermod -aG $(getent group 10 | cut -d: -f1) $USERNAME

USER $USERNAME
WORKDIR /home/$USERNAME

# Environment variable to bypass some checks
ENV IS_DEV=true

# Setup Rust
RUN rustup default stable

# Setup FVM and Dart PATH
RUN curl -fsSL https://fvm.app/install.sh | bash
RUN echo 'export PATH="$HOME/.cargo/bin:$HOME/fvm/default/bin:$HOME/fvm/bin:$PATH"' >> /home/$USERNAME/.bashrc

# Install rinf CLI
RUN cargo install rinf_cli
