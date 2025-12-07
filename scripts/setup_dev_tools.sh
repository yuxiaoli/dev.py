#!/bin/bash

# setup_dev_tools.sh
# Universal setup script for macOS and Linux to install pyenv, uv, and ruff.

set -u

APPS=("pyenv" "uv" "ruff")
FAILED=false

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_command() {
    command -v "$1" >/dev/null 2>&1
}

configure_shell() {
    local shell_config
    local shell_name=$(basename "$SHELL")

    if [ "$shell_name" = "zsh" ]; then
        shell_config="$HOME/.zshrc"
    elif [ "$shell_name" = "bash" ]; then
        if [ "$(uname)" = "Darwin" ]; then
            shell_config="$HOME/.bash_profile"
        else
            shell_config="$HOME/.bashrc"
        fi
    else
        shell_config="$HOME/.profile"
    fi

    log_info "Detected shell: $shell_name. Config file: $shell_config"
    echo "$shell_config"
}

# 1. Setup Phase
log_info "--- Setup Phase ---"

# Install pyenv
if ! check_command "pyenv"; then
    log_info "Installing pyenv..."
    if curl https://pyenv.run | bash; then
        log_info "pyenv installed."
        
        # Configure environment
        CONFIG_FILE=$(configure_shell)
        
        # Add to config if not present
        if ! grep -q 'export PYENV_ROOT="$HOME/.pyenv"' "$CONFIG_FILE"; then
            echo '' >> "$CONFIG_FILE"
            echo 'export PYENV_ROOT="$HOME/.pyenv"' >> "$CONFIG_FILE"
            echo '[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"' >> "$CONFIG_FILE"
            echo 'eval "$(pyenv init -)"' >> "$CONFIG_FILE"
            log_info "Added pyenv config to $CONFIG_FILE"
        fi

        # Load for current session
        export PYENV_ROOT="$HOME/.pyenv"
        [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
        eval "$(pyenv init -)"
    else
        log_error "Failed to install pyenv."
        FAILED=true
    fi
else
    log_info "pyenv is already installed."
fi

# Install uv
if ! check_command "uv"; then
    log_info "Installing uv..."
    if curl -LsSf https://astral.sh/uv/install.sh | sh; then
        log_info "uv installed."
        # uv installer typically updates shell config, but let's ensure it's in path for this session
        export PATH="$HOME/.cargo/bin:$PATH" 
    else
        log_error "Failed to install uv."
        FAILED=true
    fi
else
    log_info "uv is already installed."
fi

# Install ruff
if ! check_command "ruff"; then
    log_info "Installing ruff..."
    if check_command "uv"; then
        if uv tool install ruff; then
            log_info "ruff installed via uv."
            # Ensure ~/.local/bin or wherever uv installs tools is in path
            # uv tools usually go to ~/.local/bin or ~/.cargo/bin depending on version/config
            # but 'uv tool install' manages the binary availability.
            # We might need to add the uv tool bin dir to path if it's not standard.
            # Usually it's ~/.local/bin
             export PATH="$HOME/.local/bin:$PATH"
        else
            log_error "Failed to install ruff via uv."
            FAILED=true
        fi
    else
        log_error "Cannot install ruff: uv is missing."
        FAILED=true
    fi
else
    log_info "ruff is already installed."
fi

# 2. Verification Phase
log_info "--- Verification Phase ---"

for app in "${APPS[@]}"; do
    if check_command "$app"; then
        version=$($app --version 2>&1 | head -n 1)
        log_info "Verified $app: $version"
    else
        log_error "Failed to verify $app. It might not be in the PATH yet."
        FAILED=true
    fi
done

if [ "$FAILED" = true ]; then
    log_error "Setup completed with errors. Please check the logs."
    exit 1
else
    log_info "All applications are configured correctly."
    exit 0
fi
