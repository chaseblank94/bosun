# ⚓ Bosun

A developer workstation outfitting and workflow automation toolkit designed to fast-track onboarding and streamline everyday developer chores.

---

## Features

- **Automated Workstation Setup**: Automatically verifies Xcode Command Line Tools, installs Homebrew, and configures modern development tools and GUI applications.
- **AI & LLM Tooling**: Built-in support for **Ollama** (local LLMs), **Antigravity**, **Cursor**, and **aichat**.
- **Granular Tool Control**: Every application and tool has an independent toggle in [`config/bosun.config`].
- **On-Demand Tool Installer**: Install individual developer tools on the fly using `bosun install <tool-name>`.
- **Extensible Command Suite**: Built-in commands for project cloning (`load`), API debugging (`get`, `post`), Kubernetes deployments (`gcp-deploy`), system upgrades (`upgrade`), and auto-updates (`update`).
- **Directory Portable**: Runs anywhere in your terminal once installed.

---

## Quick Start

### 1. Installation

Clone this repository and run the setup script:

```bash
cd bootstrap
./install.sh
```

Then reload your shell:

```bash
source ~/.zshrc
```

---

## Usage

Once installed, use the `bosun` command from any terminal:

```bash
# View all available commands
bosun list

# View full documentation and options
bosun help

# Print version
bosun -v
```

### Managing Developer Tools & AI Apps

Check the status of all supported tools:
```bash
bosun install list
```

Install specific tools individually on demand:
```bash
bosun install ollama         # Local LLM runner
bosun install antigravity    # Antigravity coding assistant
bosun install vscode         # Visual Studio Code
bosun install docker         # Docker Desktop
bosun install python         # Python 3
bosun install node           # Node.js
bosun install java           # OpenJDK 21
```

Install all tools enabled in config:
```bash
bosun install all
```

---

## Command Reference

| Command | Syntax | Description |
| :--- | :--- | :--- |
| `help` | `bosun help` | Displays full manual and syntax reference |
| `list` | `bosun list` | Categorized listing of all available commands |
| `install` | `bosun install <tool \| all \| list>` | Installs individual or bulk developer tools and apps |
| `load` | `bosun load <repo \| url> [dir]` | Git clones a repository using configured host or full URL |
| `get` | `bosun get <URL> [flags]` | Sends an HTTP GET request with pretty JSON output |
| `post` | `bosun post <URL> <DATA> [flags]` | Sends an HTTP POST request with JSON body/file |
| `gcp-deploy` | `bosun gcp-deploy <deployment> <tag>` | Deploys container image tag to GKE Kubernetes cluster |
| `update` | `bosun update` | Pulls the latest Bosun repo updates via git |
| `upgrade` | `bosun upgrade` | Upgrades Homebrew formulas, casks, and outdated apps |
| `uninstall` | `bosun uninstall` | Removes the `bosun` alias from shell profiles |

---

## Configuration

Customize installations and defaults by editing [`config/bosun.config`]:

- **Master Category Toggles**: Enable or disable entire groups (`INSTALL_AI_TOOLS`, `INSTALL_CLI_TOOLS`, `INSTALL_DEV_PLATFORMS`, `INSTALL_LANGUAGES`, `INSTALL_GUI_APPS`).
- **Individual Toggles**: Turn specific tools on or off (`INSTALL_OLLAMA`, `INSTALL_ANTIGRAVITY`, `INSTALL_VSCODE`, `INSTALL_DOCKER`, `INSTALL_JAVA`, etc.).
- **Cloud & Git Settings**: Set your `GITLAB_HOST`, default GCP project, and Kubernetes cluster.

---

## Contributing New Commands

1. Create a new executable script in `library/<command-name>.sh`.
2. Add the command description to [`library/list.sh`] and [`library/help.sh`].
3. Bump the `VERSION` in [`config/bosun.config`].