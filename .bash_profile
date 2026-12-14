#!/usr/bin/env sh

export VISUAL=nvim
export EDITOR=nvim

# XDG variables
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_BIN_HOME="$HOME/.local/bin" # not part of the XDG spec

export PATH="$HOME/.local/bin/:$PATH"

# JAVA
JAVA_HOME="/usr/lib/jvm/default"
export PATH="$JAVA_HOME/bin:$PATH"

# PHP with Composer
export COMPOSER_HOME="$XDG_CONFIG_HOME/composer"
export COMPOSER_CACHE_DIR="$XDG_CACHE_HOME/composer"
[ -d "$COMPOSER_HOME/vendor/bin" ] && export PATH="$COMPOSER_HOME/vendor/bin:$PATH"

# PHP Symfony
[ -d "$HOME/.config/symfony-cli/bin" ] && export PATH="$HOME/.config/symfony-cli/bin:$PATH"

# Alire
[ -d "$HOME/.alire/bin/" ] && export PATH="$HOME/.alire/bin/:$PATH"

# NPM
export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Cargo
export PATH="$HOME/.cargo/bin:$PATH"

# Claude Code
export CLAUDE_CONFIG_DIR="$XDG_CONFIG_HOME/claude"
export CLAUDE_CODE_TMPDIR="$XDG_STATE_HOME/claude"
export CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR=1

alias startx="startx -- -configdir \$XDG_CONFIG_HOME/xorg"

# Do not run bashrc if display is not set
if [ -f "$HOME/.bashrc" ] && [ -n "$DISPLAY" ]; then
    . "$HOME/.bashrc"
fi
