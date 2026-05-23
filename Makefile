.PHONY: lint lint-fix install prepare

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
