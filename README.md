# Development Environment Setup

This repository contains automation scripts to set up a consistent Python development environment across Windows, macOS, and Linux.

## Tools Installed

The scripts ensure the following tools are installed and correctly configured in your PATH:

1.  **[pyenv](https://github.com/pyenv/pyenv)** (or **[pyenv-win](https://github.com/pyenv-win/pyenv-win)**): Simple Python version management.
2.  **[uv](https://github.com/astral-sh/uv)**: An extremely fast Python package installer and resolver.
3.  **[ruff](https://github.com/astral-sh/ruff)**: An extremely fast Python linter and code formatter.

## Usage

### Windows (PowerShell)

Run the PowerShell script to install and verify the tools.

```powershell
# ExecutionPolicy might need to be set to Bypass to run the script
powershell -ExecutionPolicy Bypass -File scripts/setup_dev_tools.ps1
```

**Note:** If you are running this for the first time, you may need to restart your terminal session for the `PATH` changes to take full effect, although the script attempts to refresh the environment for the current session.

### macOS / Linux (Bash/Zsh)

Run the Bash script. It will detect your shell (`bash` or `zsh`) and update the appropriate configuration file (`.bashrc`, `.bash_profile`, or `.zshrc`).

```bash
# Make the script executable
chmod +x scripts/setup_dev_tools.sh

# Run the script
./scripts/setup_dev_tools.sh
```

**Note:** After the script finishes, you may need to restart your shell or run `source <your_shell_config>` to load the new environment variables.

## Verification

After running the setup script, open a **new terminal window** and run the following commands to verify everything is working:

```bash
pyenv --version
uv --version
ruff --version
```

If all commands return version numbers, your environment is ready!
