ROOT := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
.DEFAULT_GOAL := noop
export PATH := /opt/homebrew/bin:/usr/local/bin:$(PATH)
GH_EXTENSIONS := dlvhdr/gh-dash dlvhdr/gh-enhance
SKILL_AGENTS ?=
VIMIUM_OPTION_PATH ?= ~/Downloads/vimium-options.json

# ╭────────────────────╮
# │ GENERAL / AGNOSTIC │
# ╰────────────────────╯

.PHONY: noop gh-extensions skills-export skills-install skills-update spicetify vimium-options stylus kanata mise agent-config agent-optimize agent-verify

noop:
	@:

gh-extensions:
	@for extension in $(GH_EXTENSIONS); do gh extension install "$$extension" --force; done

skills-export:
	bash skills/export.sh

skills-install:
	SKILL_AGENTS="$(SKILL_AGENTS)" bash skills/install.sh

skills-update:
	mise exec -- skills update --global --yes

spicetify:
	# Sign in to Spotify first. Create a fresh backup when Spotify has been updated.
	spicetify config current_theme RosePine color_scheme Main inject_css 1 replace_colors 1
	@if grep -q '^\[Backup\]$$' "$$(spicetify -c)"; then \
		spicetify apply || spicetify backup apply; \
	else \
		spicetify backup apply; \
	fi

vimium-options:
	@test -f $(path) && mv -f $(VIMIUM_OPTION_PATH) ./vimium/ || echo "File not found: $(path)"

stylus:
	@set -- "$(HOME)"/Downloads/stylus*.json; \
	if [ ! -f "$$1" ]; then \
		echo "No Stylus backup found"; \
		exit 1; \
	fi; \
	latest="$$(ls -t "$$@" | head -n 1)"; \
	mkdir -p "$(ROOT)stylus"; \
	mv -f "$$latest" "$(ROOT)stylus/stylus.json" || exit 1; \
	for backup in "$$@"; do [ "$$backup" = "$$latest" ] || rm -f "$$backup"; done; \
	echo "Updated $(ROOT)stylus/stylus.json"

kanata:
	npm --prefix kanata run build

mise:
	@command -v mise >/dev/null || { echo 'mise not found; install platform packages first' >&2; exit 1; }
	@test -f "$$HOME/.config/mise/config.toml" || { printf 'Run make symlink-macos or make omarchy-symlink before make mise\n' >&2; exit 1; }
	mise install

agent-config:
	bash $(ROOT)codex/render-agents.sh

agent-optimize:
	@command -v rtk >/dev/null || { echo 'rtk not found; install it first' >&2; exit 1; }
	python3 $(ROOT)codex/configure.py
	$(MAKE) agent-verify

agent-verify:
	@command -v rtk >/dev/null || { echo 'rtk not found' >&2; exit 1; }
	python3 $(ROOT)codex/configure.py --check

.PHONY: headroom-update headroom-verify agent-test agent-usage
headroom-update:
	uv tool install --python 3.13 --upgrade 'headroom-ai[proxy,mcp,code]==0.45.0'

headroom-verify:
	python3 $(ROOT)codex/verify-headroom.py

agent-test:
	python3 $(ROOT)codex/test-configure.py

agent-usage:
	python3 $(ROOT)codex/usage.py

# ╭────────────────╮
# │ MACOS SPECIFIC │
# ╰────────────────╯

.PHONY: macos-only macos-install macos-clean macos-audit macos-setup symlink-macos font-jetbrains macos-preferences karabiner svim svim-activate svim-start svim-verify
.PHONY: omniwm

omniwm: macos-only symlink-macos karabiner
	python3 $(ROOT)macos/native-menu/install.py
	python3 $(ROOT)macos/window-manager.py

.PHONY: native-menu
native-menu: macos-only
	python3 $(ROOT)macos/native-menu/install.py

macos-only:
	@test "$$(uname)" = Darwin || { echo 'This target requires macOS' >&2; exit 1; }

symlink-macos macos-install macos-clean macos-audit macos-setup font-jetbrains macos-preferences karabiner svim svim-activate svim-start svim-verify: macos-only

symlink-macos:
	bash $(ROOT)symlink-macos.sh

macos-install:
	bash $(ROOT)macos-packages.sh install

macos-clean:
	# Review carefully: removes Homebrew packages outside brew/Brewfile.
	bash $(ROOT)macos-packages.sh clean

macos-audit:
	bash $(ROOT)macos-packages.sh audit

macos-setup:
	bash $(ROOT)macos-setup.sh

font-jetbrains:
	@font_archive=$$(mktemp); trap 'rm -f "$$font_archive"' EXIT; curl -fL -o "$$font_archive" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip; unzip -o "$$font_archive" -d "$$HOME/Library/Fonts/"

macos-preferences:
	./macos-preferences.sh

karabiner:
	yarn --cwd karabiner build

svim:
	# Patched service prevents SketchyVim child-process leaks; grant Accessibility before starting it.
	./svim/install.sh
	@printf 'Grant Accessibility to ~/.local/opt/svim/bin/svim, then run: make svim-start\n'

svim-activate:
	./svim/activate.sh

svim-start:
	./svim/activate.sh --skip-build

svim-verify:
	./svim/verify.sh 300

# ╭──────────────────╮
# │ OMARCHY SPECIFIC │
# ╰──────────────────╯

.PHONY: omarchy-only omarchy-symlink omarchy-install omarchy-update omarchy-clean omarchy-audit omarchy-setup hyprland-reload omarchy-reload kanata-setup kanata-restart

omarchy-only:
	@test "$$(uname)" = Linux && command -v omarchy >/dev/null || { echo 'This target requires Omarchy' >&2; exit 1; }

omarchy-symlink omarchy-install omarchy-clean omarchy-audit omarchy-setup hyprland-reload omarchy-reload kanata-setup kanata-restart: omarchy-only

omarchy-symlink:
	chmod +x ./symlink-omarchy.sh
	./symlink-omarchy.sh

omarchy-update: omarchy-only
	bash ./omarchy-packages.sh update

omarchy-install:
	chmod +x ./omarchy-packages.sh
	./omarchy-packages.sh install

omarchy-clean:
	chmod +x ./omarchy-packages.sh
	./omarchy-packages.sh clean

omarchy-audit:
	chmod +x ./omarchy-packages.sh
	./omarchy-packages.sh audit

omarchy-setup:
	chmod +x ./omarchy-setup.sh
	./omarchy-setup.sh setup

hyprland-reload:
	hyprctl reload
	hyprctl configerrors

omarchy-reload: omarchy-symlink hyprland-reload
	omarchy-shell shell rescanPlugins
	omarchy restart shell

kanata-setup:
	$(MAKE) kanata
	$(MAKE) omarchy-install
	$(MAKE) omarchy-symlink
	./kanata/setup.sh

kanata-restart: kanata
	kanata_cmd_allowed --check --cfg "$$HOME/.config/kanata/kanata.kbd"
	systemctl --user daemon-reload
	systemctl --user restart kanata.service
	systemctl --user --no-pager --full status kanata.service
