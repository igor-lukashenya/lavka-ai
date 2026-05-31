.PHONY: lint lint-fix install prepare release-patch release-minor release-major

# Lint all markdown files
lint:
	npx markdownlint-cli2 "**/*.md" "#node_modules" "#legacy" "#docs/archive" "#.pi"

# Auto-fix markdown formatting issues
lint-fix:
	npx markdownlint-cli2 --fix "**/*.md" "#node_modules" "#legacy" "#docs/archive" "#.pi"

# Install dependencies
install:
	npm install

# Setup husky hooks
prepare:
	npx husky

# Version bump and release
release-patch:
	npm version patch -m "Release v%s"

release-minor:
	npm version minor -m "Release v%s"

release-major:
	npm version major -m "Release v%s"
