# CR3W

CR3W is read as crew.

## Purpose
- This repo is the source-of-truth for the shared Pi runtime.
- Shared agents, chains, and skills live in `./.pi/`.
- Project-specific overlays live in `./configs/<project>/overlay/`.
- Machine-local configuration lives in `./.local/` and is gitignored.

## Working Rules
- Edit shared Pi resources here, not in generated copies under external project roots.
- Edit project overlays here, then run `scripts/pi-sync-projects.ps1`.
- Rebuild global runtime links and generated user files with `scripts/pi-bootstrap.ps1`.
- If a generated file in a project root needs a manual change, move that change back into CR3W so it becomes part of the source-of-truth.

## Generated Runtime Layout
- Global runtime target: `~/.pi/agent/`
- Project runtime targets: `<project-root>/AGENTS.md`, `<project-root>/.pi/settings.json`, and `<project-root>/.pi/cr3w/*`

## Validation
- Use `scripts/pi-doctor.ps1` to inspect runtime state.
- Use `scripts/validate-setup.ps1` to validate project mappings and repo availability.
