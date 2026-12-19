# uv tools are not listed here: uv-tools.txt is their manifest, and Homebrew
# rejects the file:// sources `brew bundle dump` writes for local ones.
# The OS.linux? / OS.mac? blocks are hand-written: `brew bundle dump` would
# flatten them, so merge a fresh dump into this file rather than replacing it.
tap "anomalyco/tap", "https://github.com/anomalyco/homebrew-tap.git"
tap "christo-auer/eilmeldung", "https://github.com/christo-auer/eilmeldung"
tap "gastownhall/beads", "https://github.com/gastownhall/homebrew-beads.git"
tap "librespeed/tap", trusted: true
tap "stevedylandev/mast-cli"
tap "tiann/tap"
# All-in-one AI-Powered CLI Chat & Copilot
brew "aichat"
# Text processor and publishing toolchain for AsciiDoc
brew "asciidoctor"
# Code searching, linting, rewriting
brew "ast-grep"
# Yet another cross-platform graphical process/system monitor
brew "bottom"
# Resource monitor. C++ version and continuation of bashtop and bpytop
brew "btop"
# Binary installation for rust projects
brew "cargo-binstall"
# Manage your dotfiles across multiple diverse machines, securely
brew "chezmoi"
# Utility that creates projects from templates
brew "cookiecutter"
# Diff that understands syntax
brew "difftastic"
# Official Go implementation of the Ethereum protocol
brew "ethereum"
# Modern, maintained replacement for ls
brew "eza"
# Command-line fuzzy finder written in Go
brew "fzf"
# GitHub command-line tool
brew "gh"
# Distributed revision control system
brew "git"
# Syntax-highlighting pager for git and diff output
brew "git-delta"
# Command-line tool to show clear git graphs arranged for your branching model
brew "git-graph"
# Open-source GitLab command-line tool
brew "glab"
# Open source programming language to build simple/reliable/efficient software
brew "go"
# Signal Messenger client for terminal
brew "gurk"
# Post-modern modal text editor
brew "helix"
# Client library for huggingface.co hub
brew "hf"
# Configurable static site generator
brew "hugo"
# C/C++ and Java libraries for Unicode and globalization
brew "icu4c@76"
# Git-compatible distributed version control system
brew "jj"
# Command-line note taker
brew "jrnl"
# Handy way to save and run project-specific commands
brew "just"
# TUI for Jujutsu/jj
brew "lazyjj"
# LLM inference in C/C++
brew "llama.cpp"
# Find what models run on your hardware
brew "llmfit"
# Terminal image, video, directory, and Markdown viewer
brew "mcat"
# Create modern online books from Markdown files
brew "mdbook"
# Provides a formatted and highlighted view of Markdown files in Terminal
brew "mdless"
# Terminal e-mail client and e-mail client library
brew "meli"
# Lossless mp3 normalizer with statistical analysis
brew "mp3gain"
# Search tool like grep and The Silver Searcher
brew "ripgrep"
# Command-line and local web note-taking, bookmarking, and archiving
brew "nb"
# E-mail reader with support for Notmuch, NNTP and much more
brew "neomutt"
# Ambitious Vim-fork focused on extensibility and agility
brew "neovim"
# Open-source, cross-platform JavaScript runtime environment
brew "node"
# AI coding agent, built for the terminal
brew "opencode"
# Tool for managing OCI containers and pods
brew "podman"
# Protocol buffers (Google's data interchange format)
brew "protobuf"
# Core utilities for Python packages
brew "python-packaging"
# Extremely fast Python linter, written in Rust
brew "ruff"
# Rich git commit graph in your terminal
brew "serie"
# CLI and dbus interface for WhisperSystems/libsignal-service-java
brew "signal-cli"
# Cross-shell prompt for astronauts
brew "starship"
# Modernized, complete, self-contained TeX/LaTeX engine
brew "tectonic"
# Simple CalDAV-based todo manager
brew "todoman"
# Parser generator tool
brew "tree-sitter-cli"
# Terminal UI OS (Terminal Multiplexer)
brew "tuios"
# Fast, keyboard-driven terminal UI for todo.txt
brew "tuxedo"
# Extremely fast Python package installer and resolver, written in Rust
brew "uv"
# Command-line client for WebSockets
brew "websocat"
# Python-powered, cross-platform, Unix-gazing shell language and command prompt
brew "xonsh"
# Blazing fast terminal file manager written in Rust, based on async I/O
brew "yazi"
# Pluggable terminal workspace, with terminal multiplexer as the base feature
brew "zellij"
# Shell extension to navigate your filesystem faster
brew "zoxide"
# Command-line client for LibreSpeed
brew "librespeed/tap/librespeed-cli"
vscode "anthropic.claude-code"
vscode "arcticicestudio.nord-visual-studio-code"
vscode "asvetliakov.vscode-neovim"
vscode "catppuccin.catppuccin-vsc"
vscode "eamodio.gitlens"
vscode "github.copilot"
vscode "github.copilot-chat"
vscode "github.remotehub"
vscode "github.vscode-pull-request-github"
vscode "gitpod.gitpod-desktop"
vscode "janisdd.vscode-edit-csv"
vscode "maketes.git-patch-utility"
vscode "mechatroner.rainbow-csv"
vscode "ms-azuretools.vscode-containers"
vscode "ms-python.debugpy"
vscode "ms-python.python"
vscode "ms-python.vscode-pylance"
vscode "ms-python.vscode-python-envs"
vscode "ms-toolsai.jupyter"
vscode "ms-toolsai.jupyter-keymap"
vscode "ms-toolsai.jupyter-renderers"
vscode "ms-vscode-remote.remote-containers"
vscode "ms-vscode-remote.remote-ssh"
vscode "ms-vscode.azure-repos"
vscode "ms-vscode.remote-explorer"
vscode "ms-vscode.remote-repositories"
vscode "ms-vsliveshare.vsliveshare"
vscode "ms-vsliveshare.vsliveshare-pack"
vscode "quarto.quarto"
vscode "redhat.vscode-yaml"
vscode "sourcegraph.amp"
go "github.com/samyakbardiya/trex"
cargo "ethersync"
cargo "fd-find"
cargo "radicle-tui"
cargo "rana"
cargo "rtop"
cargo "rustlings"
cargo "starship-jj"
cargo "texlab"
cargo "weathr"
npm "@agentclientprotocol/claude-agent-acp"
npm "@anvil-works/anvil-cli"
npm "@anvil-works/anvil-pyright"
npm "@displaydev/cli"
npm "@ethersphere/bee-dashboard"
npm "@ethersphere/swarm-cli"
npm "@opengsd/gsd-core"
npm "@sourcegraph/amp"
npm "@tobilu/qmd"
npm "@vedanth/context7"
npm "corepack"
npm "ctx7"
npm "defuddle"
npm "jspm"
npm "omnipin"

# Linux only: an OCI runtime podman uses there, the headset tap, the
# clipboard-history suite (X11/Wayland) and flatpaks.
if OS.linux?
  tap "sapd/headsetcontrol"
  # Fast and lightweight fully featured OCI runtime and C library
  brew "crun"
  cargo "clipboard-history"
  cargo "clipboard-history-egui"
  cargo "clipboard-history-server"
  cargo "clipboard-history-tui"
  cargo "clipboard-history-x11"
  flatpak "com.github.Murmele.Gittyup"
  flatpak "io.github.chidiwilliams.Buzz"
  flatpak "io.github.nokse22.high-tide"
  flatpak "io.podman_desktop.PodmanDesktop"
  flatpak "it.mijorus.gearlever"
end

# macOS only: things the Linux machine gets from apt (apt-packages.txt), plus
# the GUI apps and font that kitty.conf expects.
if OS.mac?
  brew "age"
  brew "bat"
  brew "ca-certificates"  # .mbsyncrc points CertificateFile at its cert.pem
  brew "direnv"
  brew "fish"
  brew "isync"
  brew "khal"
  brew "khard"
  brew "lazygit"
  brew "mosh"
  brew "vdirsyncer"
  brew "w3m"
  cask "font-fira-code"
  cask "kitty"
end
