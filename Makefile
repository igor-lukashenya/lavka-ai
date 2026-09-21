.PHONY: validate check lint lint-fix install release-patch release-minor release-major

# Validate the repo against the Agent Plugins Specification 1.0.0
validate:
	node scripts/validate-plugin.mjs

# Validate the plugin manifest and lint markdown
check: validate lint

# Lint all markdown files
lint:
	npx markdownlint-cli2 "**/*.md" "#node_modules"

# Auto-fix markdown formatting issues
lint-fix:
	npx markdownlint-cli2 --fix "**/*.md" "#node_modules"

# Install dependencies
install:
	npm install

# Version bump and release
release-patch:
	npm version patch -m "Release v%s"

release-minor:
	npm version minor -m "Release v%s"

release-major:
	npm version major -m "Release v%s"
