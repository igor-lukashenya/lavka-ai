# Execution Plan: Add "Paste Content" Option to NA Integrations Installer

## Goal
Add a 4th configuration option to the Inno Setup installer (`NAIntegrationsSetup.iss`) that allows users to paste valid JSON content directly, which the installer writes as `na-configuration.json` and `na-subscription.json`.

## Current State
- **File**: `C:\Cargill\Nutrient-Analysis-API\integrations\packaging\InnoSetup\NAIntegrationsSetup.iss`
- **Existing 3 options** (per file page):
  1. Browse for a local file
  2. Download from URL
  3. Skip — configure manually later
- **Target files**:
  - `{app}\data\na-configuration.json`
  - `{app}\data\na-subscription.json`

## Target State
- **4 options** (per file page):
  1. Browse for a local file
  2. Download from URL
  3. **Paste JSON content** ← NEW
  4. Skip — configure manually later

When option 3 is selected, a `TMemo` (multi-line text input, monospace font) appears where the user pastes JSON. On "Next", the installer validates it's valid JSON using PowerShell `ConvertFrom-Json`, and writes the content to the target file at post-install.

---

## Tasks

### Task 1: Add `RadioContent` radio button and `ContentMemo` to each page

**File**: `NAIntegrationsSetup.iss` — `[Code]` section

**Changes**:
- Add new variables: `ConfigRadioContent`, `ConfigContentMemo`, `SubRadioContent`, `SubContentMemo`
- In `CreateFileProvisionPage`, add a new radio button "Paste JSON content" between "Download from URL" and "Skip"
- Add a `TMemo` control below it (monospace Consolas 9pt, scroll bars, ~120px height)
- Update `UpdateFilePageControls` to show/hide the memo based on radio selection

**Acceptance**: New radio + memo appear on both pages. Memo shown only when "Paste JSON content" selected.

---

### Task 2: Add JSON validation via PowerShell

**File**: `NAIntegrationsSetup.iss` — `[Code]` section

**Changes**:
- Add `ValidateJsonContent(Content: String): Boolean` function
  - Saves content to `{tmp}\validate-json.tmp`
  - Calls `powershell.exe -NoProfile -Command "Get-Content '{tmp}\validate-json.tmp' -Raw | ConvertFrom-Json | Out-Null; exit 0"` (exit 1 on catch)
  - Returns True if exit code = 0
  - Cleans up temp file
- In `NextButtonClick`, when on ConfigPage/SubPage and RadioContent is checked:
  - Validate memo is not empty
  - Validate JSON via `ValidateJsonContent`
  - Show error MsgBox and block navigation if invalid

**Acceptance**: Invalid JSON shows error, prevents navigation. Valid JSON passes through.

---

### Task 3: Update `GetFileSource` and file writing logic for content option

**File**: `NAIntegrationsSetup.iss` — `[Code]` section

**Changes**:
- Option A (simpler): Add a new function `GetContentSource` that returns memo text when RadioContent is checked
- In `CurStepChanged(ssPostInstall)`:
  - After existing `Source := GetFileSource(...)` check
  - If RadioContent is checked, use `SaveStringToFile(DataDir + '\na-configuration.json', ConfigContentMemo.Text, False)` directly
  - Same pattern for subscription file
- Update `InstallConfigResult` / `InstallSubResult` to say `'created from pasted content'`

**Acceptance**: Pasted JSON content is written to correct files in `{app}\data\`.

---

### Task 4: Update `CreateFileProvisionPage` signature and callers

**File**: `NAIntegrationsSetup.iss` — `[Code]` section

**Changes**:
- Add `RadioContent: TRadioButton` and `ContentMemo: TMemo` to the procedure's `var` parameters
- Update both `InitializeWizard` calls to pass the new variables
- Ensure the page layout has adequate vertical space (adjust Y positions)

**Acceptance**: Both pages render correctly with 4 options, no overlapping controls.

---

### Task 5: Update Welcome message and Summary page

**File**: `NAIntegrationsSetup.iss` — `[Messages]` and `[Code]` sections

**Changes**:
- Update `WelcomeLabel2` text to mention the new "paste content" option
- In `UpdateSummaryPage`, show `'created from pasted content'` result text correctly

**Acceptance**: Welcome page reflects new option. Summary shows correct status.

---

### Task 6: Test scenarios

**Manual testing (no code changes)**:
1. Select "Paste JSON content" → paste valid `na-configuration.json` → Next → should pass
2. Select "Paste JSON content" → paste invalid JSON → Next → should show error
3. Select "Paste JSON content" → leave empty → Next → should show "cannot be empty" error
4. Select "Paste JSON content" for config, "Browse" for subscription → both files created correctly
5. Upgrade install with existing files → "Paste JSON content" overwrites correctly
6. All 3 other options still work unchanged

---

## File to Modify

| File | Path |
|------|------|
| `NAIntegrationsSetup.iss` | `C:\Cargill\Nutrient-Analysis-API\integrations\packaging\InnoSetup\NAIntegrationsSetup.iss` |

## Dependencies
- Tasks 1 and 4 are tightly coupled (radio + memo creation inside the shared helper)
- Task 2 (validation) is independent, can be developed first or in parallel
- Task 3 depends on Task 1 (needs the memo variable to exist)
- Task 5 is cosmetic, do last
- Task 6 after all code changes

## Execution Order
```
Task 1 + Task 4 (combined - UI controls)
    ↓
Task 2 (validation function + NextButtonClick)
    ↓
Task 3 (file writing logic)
    ↓
Task 5 (messages and summary)
    ↓
Task 6 (testing)
```

## Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| TMemo height pushes "Skip" radio off-screen | UI broken | Use ~100px memo height, test at 96 DPI |
| PowerShell not available (Server Core, etc.) | Validation fails | Fallback: basic `{` / `}` bracket check |
| Large JSON paste (>100KB) | Slow validation | Accept — typical configs are <5KB |
| UTF-8 BOM issues | File unreadable by service | Use `SaveStringToFile` without BOM, test with service |

## Estimated Effort
- **Implementation**: ~2-3 hours (single .iss file, ~80 lines added)
- **Testing**: ~1 hour (manual installer runs)
- **Total**: ~3-4 hours
