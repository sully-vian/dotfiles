SHELL := /usr/bin/env sh
.SHELLFLAGS := -euo pipefail -c
MAKEFLAGS += --warn-undefined-variables

PREFIX = $(HOME)/.local
SRC = $(PREFIX)/src
CONFIG = $(XDG_CONFIG_HOME)
SITES = $(SRC)/sites

CYAN  := $(if $(MAKE_TERMOUT),$(shell printf '\033[36m'))
RESET := $(if $(MAKE_TERMOUT),$(shell printf '\033[0m'))
LOG := printf "$(CYAN)[DOTFILES] %s$(RESET)\n"

COMPLETIONS_DIR=$(XDG_DATA_HOME)/bash-completion/completions

FONT_DIR=$(PREFIX)/share/fonts
FONT_NAME=FiraCode

.PHONY: help install stow update check shellcheck luacheck completions ansi symfony-lsp phpantom_lsp fonts st dmenu tmux

.DEFAULT_GOAL := help

help: ## Show this help message
	@rg '^([ a-zA-Z_-]+): [ a-zA-Z_-]*## (.*)$$' -r $$'$(CYAN)$$1$(RESET)\t$$2' $(MAKEFILE_LIST) | column -t -s $$'\t'

install: update fonts completions ansi st dmenu tmux stow ## Install everything

stow: ## Generate symlinks
	@$(LOG) "Generating symlinks"
	stow .

update: ## Update JS and nvim packages and suckless submodules
	@$(LOG) "Updating JS/TS packages"
	bun update --latest
	@$(LOG) "Updating Neovim packages"
	nvim --headless -c 'lua vim.pack.update(nil, { force = true })' -c 'qa'; echo
	@$(LOG) "Updating suckless submodules"
	git submodule update --remote --recursive
	@$(LOG) "Updating Symfony LSP"
	$(MAKE) symfony-lsp
	$(MAKE) phpantom_lsp

check: luacheck shellcheck ## Statically check code

shellcheck: ## Statically check shell scripts
	@$(LOG) "Checking shell scripts"
	fd -H -t f -E .git -E .local/src -X file | rg -i "sh(ell)? script" | cut -d: -f1 | xargs shellcheck -x

luacheck: ## Statically check Lua files
	@$(LOG) "Checking Neovim Lua files"
	lua-language-server --check $(CONFIG)/nvim --checklevel=Hint

completions: ## Download or generate bash-completion scripts
	mkdir -p $(COMPLETIONS_DIR)
ifneq (,$(shell command -v bun 2> /dev/null))
	@$(LOG) "Installing bun completion"
	bun completions > $(COMPLETIONS_DIR)/bun
endif
ifneq (,$(shell command -v symfony 2> /dev/null))
	@$(LOG) "Installing Symfony CLI completion"
	symfony completion > $(COMPLETIONS_DIR)/symfony
endif

ansi: ## Download ansi script
	@$(LOG) "Downloading ansi script"
	curl -L git.io/ansi > $(XDG_BIN_HOME)/ansi
	chmod +x $(XDG_BIN_HOME)/ansi

symfony-lsp: ## Download the latest Symfony Language Server
	@$(LOG) "Downloading symfony-lsp"
	gh release download --repo symfony/language-tools --pattern "*-linux-x64.tar.gz" --output /tmp/symfony-lsp.tar.gz --clobber
	tar -xzf /tmp/symfony-lsp.tar.gz -C $(XDG_BIN_HOME) --strip-components=1 --wildcards "*/symfony-lsp"
	@$(LOG) "Updated to $$( $(XDG_BIN_HOME)/symfony-lsp --version )"

phpantom_lsp: ## Download the latest PHPantom Language Server
	@$(LOG) "Downloading phpantom_lsp"
	gh release download --repo PHPantom-dev/phpantom_lsp --pattern "*x86_64-*-linux-gnu.tar.gz" --output /tmp/phpantom_lsp.tar.gz --clobber
	tar -xvf /tmp/phpantom_lsp.tar.gz -C $(XDG_BIN_HOME)
	@$(LOG) "Updated to $$( $(XDG_BIN_HOME)/phpantom_lsp --version )"
	@$(LOG) "Installing PhpStorm stubs"
	composer global require jetbrains/phpstorm-stubs

fonts: ## Download the latest Fira Code Nerd Font and rebuild font cache
	@$(LOG) "Downloading $(FONT_NAME) archive"
	curl -fLo /tmp/$(FONT_NAME).tar.xz https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$(FONT_NAME).tar.xz
	@$(LOG) "Extracting TTF files"
	tar -xf /tmp/$(FONT_NAME).tar.xz -C $(FONT_DIR) --wildcards "*.ttf"
	@$(LOG) "Updating font cache"
	fc-cache -fv

st dmenu: ## Build st and dmenu
	@$(LOG) "cleaning $(SRC)/$@ before build"
	@git -C $(SRC)/$@ reset --hard HEAD --quiet
	@git -C $(SRC)/$@ clean -fd --quiet

	@while read -r patch; do \
		$(LOG) "Applying $$patch patch"; \
		patch -d $(SRC)/$@ -p1 < $(SITES)/$$patch || exit 1; \
	done < $(CONFIG)/$@/patches
	# @for patch in $$(cat $(CONFIG)/$@/patches); do \
		# patch_file=$$(cd $(SITES) && git log -1 --format="" --name-only tools.suckless.org/$@/patches/$$patch/*.diff); \
		# $(LOG) "Applying $$patch patch: $$patch_file"; \
		# patch -d $(SRC)/$@ -p1 < $(SITES)/$$patch_file; \
	# done;
	cp $(CONFIG)/$@/config.h $(SRC)/$@/config.def.h

	rm -f $(PREFIX)/bin/$@ # remove target binary to prevent symlink traversal

	$(MAKE) -C $(SRC)/$@ clean install PREFIX=$(PREFIX)
	if [ "$@" = "dmenu" ]; then \
		$(LOG) "Renaming compiled dmenu and restoring wrapper script"; \
		mv $(PREFIX)/bin/dmenu $(PREFIX)/bin/dmenu_bin; \
		$(MAKE) stow; \
	fi

	@$(LOG) "cleaning $(SRC)/$@ after build"
	@git -C $(SRC)/$@ reset --hard HEAD --quiet
	@git -C $(SRC)/$@ clean -fd --quiet

tmux:
	@$(LOG) "cleaning $(SRC)/$@ before build"
	git -C $(SRC)/$@ clean -fdx --quiet
	cd $(SRC)/$@ && sh autogen.sh && ./configure --prefix=$(PREFIX)
	$(MAKE) -C $(SRC)/$@ install
	@$(LOG) "Installed $$( $(PREFIX)/bin/$@ -V )"
	@$(LOG) "cleaning $(SRC)/$@ after build"
	git -C $(SRC)/$@ clean -fdx --quiet
