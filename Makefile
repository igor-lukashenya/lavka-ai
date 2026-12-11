.PHONY: help validate agents agents-check manifests manifests-check check lint lint-fix install install-plugins list new-plugin bump test-install

# Show the available targets
help:
	@grep -E '^[a-z-]+:.*?## .*$$' $(MAKEFILE_LIST) | sed 's/:.*## /\t/' | expand -t24

# Validate every plugin against the Agent Plugins Specification 1.0.0
validate: ## Validate every plugin against Agent Plugins 1.0.0
	node scripts/validate.mjs

# Regenerate the per-client agent files for every plugin
agents: ## Regenerate per-client agent files
	node scripts/generate-agents.mjs

agents-check: ## Fail if the generated agent files are out of date
	node scripts/generate-agents.mjs --check

# Regenerate the per-client plugin shims and marketplace catalogs
manifests: ## Regenerate plugin shims and marketplace catalogs
	node scripts/generate-manifests.mjs

manifests-check: ## Fail if the generated manifests are out of date
	node scripts/generate-manifests.mjs --check

# Validate, verify nothing generated has drifted, then lint markdown
check: validate manifests-check agents-check lint test-install ## Run every check

test-install: ## Test the curl bootstrap installer (install.sh)
	bash scripts/test-bootstrap.sh

lint: ## Lint all markdown files
	npx markdownlint-cli2 "**/*.md" "#node_modules"

lint-fix: ## Auto-fix markdown formatting issues
	npx markdownlint-cli2 --fix "**/*.md" "#node_modules"

install: ## Install dependencies
	npm install

# Install plugins into the AI tools on this machine, cloning over HTTPS by default (SSH=1 for SSH).
#   make install-plugins                        every plugin, every tool
#   make install-plugins PLUGINS=cr3w           one plugin
#   make install-plugins TOOL=claude            one tool
#   make install-plugins LOCAL=1                register this working copy
install-plugins: ## Install plugins locally (PLUGINS=, TOOL=, LOCAL=1, SSH=1)
	./scripts/install.sh $(if $(TOOL),--tool $(TOOL)) $(if $(LOCAL),--local) $(if $(SSH),--ssh) $(if $(HTTPS),--https) $(PLUGINS)

# Print the catalog, or one plugin's install commands: make list PLUGIN=cr3w
list: ## List plugins (PLUGIN=<name> for install commands)
	@node scripts/list.mjs $(PLUGIN)

# Scaffold a new plugin: make new-plugin NAME=obsidian DESC="..."
new-plugin: ## Scaffold a new plugin (NAME= required; DESC=, DISPLAY_NAME=, CATEGORY= optional)
ifndef NAME
	$(error NAME is required, e.g. make new-plugin NAME=obsidian DESC="My notes")
endif
	node scripts/new-plugin.mjs $(NAME) $(if $(DESC),--desc "$(DESC)") $(if $(DISPLAY_NAME),--display "$(DISPLAY_NAME)") $(if $(CATEGORY),--category "$(CATEGORY)")

# Bump one plugin, regenerate, commit and tag:
#   make bump PLUGIN=cr3w LEVEL=minor
#   make bump PLUGIN=cr3w VERSION=2.4.0
bump: ## Bump one plugin (PLUGIN= with LEVEL= or VERSION=)
ifndef PLUGIN
	$(error PLUGIN is required, e.g. make bump PLUGIN=cr3w LEVEL=minor)
endif
ifdef VERSION
	node scripts/bump.mjs $(PLUGIN) --version $(VERSION)
else
ifndef LEVEL
	$(error LEVEL or VERSION is required, e.g. make bump PLUGIN=cr3w LEVEL=minor)
endif
	node scripts/bump.mjs $(PLUGIN) $(LEVEL)
endif
