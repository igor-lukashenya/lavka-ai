.PHONY: agents agents-check validate check lint lint-fix install bump bump-patch bump-minor bump-major sync-version release-patch release-minor release-major

# Validate the repo against the Agent Plugins Specification 1.0.0
validate:
	node scripts/validate-plugin.mjs

# Regenerate the per-client agent files from agent-sources/
agents:
	node scripts/generate-agents.mjs

# Fail if the generated agent files are out of date
agents-check:
	node scripts/generate-agents.mjs --check

# Validate manifests and generated agents, then lint markdown
check: validate agents-check lint

# Lint all markdown files
lint:
	npx markdownlint-cli2 "**/*.md" "#node_modules"

# Auto-fix markdown formatting issues
lint-fix:
	npx markdownlint-cli2 --fix "**/*.md" "#node_modules"

# Install dependencies
install:
	npm install

# Bump the version across every manifest, then commit and tag.
# The npm `version` lifecycle hook runs scripts/sync-version.mjs and stages the
# per-tool manifests, so all of them land in the single release commit.
bump-patch:
	npm version patch -m "Release v%s"

bump-minor:
	npm version minor -m "Release v%s"

bump-major:
	npm version major -m "Release v%s"

# Bump to an explicit version: make bump VERSION=2.2.0
bump:
ifndef VERSION
	$(error VERSION is required, e.g. make bump VERSION=2.2.0)
endif
	npm version $(VERSION) -m "Release v%s"

# Rewrite every manifest to match package.json's version (no commit or tag)
sync-version:
	node scripts/sync-version.mjs

# Deprecated aliases for the bump targets
release-patch: bump-patch
release-minor: bump-minor
release-major: bump-major
