# ~/.config/fish/config.fish
# Ported from dot_xonshrc. Complex helpers live in functions/*.fish;
# autovox-style venv hook lives in conf.d/autovox.fish.

# ───── Environment ─────
set -gx EDITOR nvim
# set -gx PYTEST_ADDOPTS "--pdbcls pudb.debugger:Debugger --capture=no"
set -gx DOCKER_BUILDKIT 1
set -gx BAT_THEME Nord
set -gx OLLAMA_API_BASE http://localhost:11434
set -gx OLLAMA_FAKE_API_KEY fake
set -gx PODMAN_COMPOSE_WARNING_LOGS false
set -gx OPENCODE_EXPERIMENTAL_LSP_TOOL true
set -gx TODO_DIR $HOME/Nextcloud/todo
set -gx TODO_FILE $TODO_DIR/todo.txt
set -gx DONE_FILE $TODO_DIR/done.txt

# ───── PATH (prepended, idempotent) ─────
# Homebrew: Apple Silicon prefix on macOS, Linuxbrew elsewhere.
set -l brew_prefix /home/linuxbrew/.linuxbrew
test (uname) = Darwin; and set brew_prefix /opt/homebrew
fish_add_path -p \
    $HOME/AppImages \
    $HOME/.cargo/bin \
    $HOME/.radicle/bin \
    $HOME/.local/bin \
    $HOME/bin \
    $HOME/go/bin \
    $HOME/.bun/bin \
    $brew_prefix/bin \
    $brew_prefix/sbin

# ───── Interactive-only ─────
if status is-interactive
    # Suppress the "Welcome to fish…" banner on shell start.
    set -g fish_greeting ""

    # was $VI_MODE = True
    fish_vi_key_bindings

    # Lets the curses pinentry find this terminal when gpg asks for a passphrase.
    set -gx GPG_TTY (tty)

    # ── Abbreviations (expand inline on space/enter — fish's idiom over alias) ──
    abbr -a gst git status
    abbr -a gco git checkout
    abbr -a gcm git checkout main
    abbr -a glg git log --oneline --graph --decorate

    abbr -a rm trash
    abbr -a ssh kitty +kitten ssh
    abbr -a 'nvim.basic' nvim -u ~/.config/nvim/basic.lua

    if test (uname) = Darwin
        # macOS has `open` and pbcopy natively; Homebrew installs bat as `bat`.
        abbr -a cat bat
    else
        abbr -a open xdg-open
        abbr -a bat batcat
        abbr -a cat batcat
        abbr -a gearlever flatpak run it.mijorus.gearlever
        abbr -a xclip xclip -selection clipboard
    end

    # ── Tool init ──
    type -q starship; and starship init fish | source
    type -q zoxide; and zoxide init --cmd cd fish | source
    type -q direnv; and direnv hook fish | source
    type -q mnemosyne; and mnemosyne shellenv --shell fish | source
end

# gurk: database passphrase comes from the login keyring, not the config file
if test (uname) = Darwin
    set -gx GURK_PASSPHRASE_COMMAND "security find-generic-password -s gurk -a passphrase -w"
else
    set -gx GURK_PASSPHRASE_COMMAND "secret-tool lookup service gurk key passphrase"
end
