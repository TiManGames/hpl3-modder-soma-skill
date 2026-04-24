# HPL3 Modder Codex Skill

This repository contains a Codex skill for working on SOMA / HPL3 Engine mods.

The skill is designed to make Codex more reliable when helping with AngelScript map scripts, `.hps` debugging, entity callback behavior, map/script wiring, and SOMA modding workflow questions.

## What The Skill Does

`hpl3-modder` gives Codex a strict workflow for SOMA modding tasks:

- Classifies requests as scripting or non-scripting.
- Requires local source checks before changing `.hps` behavior.
- Uses `hps_api.hps`, Wiki references, existing map scripts, and local project scripts as the first source of truth for scripting work.
- Requires exact entity, area, callback, and timer tracing before simplifying behavior.
- Uses copied HPL3/SOMA wiki references for non-scripting topics such as config, map creation, editor workflow, asset pipeline, packaging, launcher behavior, and debug tooling.
- Makes Codex cite local file paths and clearly separate documented behavior from assumptions.

The goal is to avoid shallow API-only answers and make Codex follow the way HPL3 behavior is actually wired in SOMA maps.

## Folder Layout

Expected published structure:

```text
.codex/
|-- README.md
`-- skills/
    `-- hpl3-modder/
        |-- SKILL.md
        |-- agents/
        |   `-- openai.yaml
        |-- references/
        |   |-- local-scripting-sources.md
        |   |-- scripting-behavior-checklist.md
        |   |-- wiki-guidance.md
        |   `-- wiki/
        `-- scripts/
            |-- README.md
            `-- mediawiki_export_to_md.ps1
```

The required file is:

```text
.codex/skills/hpl3-modder/SKILL.md
```

The `references` directory is strongly recommended because the skill explicitly points Codex to those files. The `scripts` directory is optional, but useful for regenerating local Markdown references from a MediaWiki XML export.

## Install Into A Project

Use this when you want the skill to apply only inside one SOMA workspace.

1. Clone or copy this repository into the SOMA project folder.
2. Ensure the skill file exists at:

```text
<SOMA folder>/.codex/skills/hpl3-modder/SKILL.md
```

3. Open Codex from that SOMA folder.
4. Ask a SOMA/HPL3 scripting or modding question. Codex should detect and use the `hpl3-modder` skill.

Example target path on Windows:

```text
C:\Program Files (x86)\Steam\steamapps\common\SOMA\.codex\skills\hpl3-modder\SKILL.md
```

## Recommended SOMA Workspace Files

For best results, use this skill from a SOMA install or mod workspace that includes:

- `hps_api.hps`
- `hps_syntax.xml`
- `script/**/*.hps`
- `maps/**/*.hps`
- `mods/**/maps/**/*.hps`
- `mods/**/maps/**/*.hpm`
- split HPL3 map sidecar files such as `*.hpm_Entity` and `*.hpm_Area`

The skill is most useful when Codex can inspect real map scripts and exact entity or area names.

## Usage Examples

Good prompts for this skill:

```text
Debug why this collision callback fires but the lamp does not turn on.
```

```text
Refactor this sample_map.hps behavior without changing the visible result.
```

```text
Help me write a stamina module for the player
```

```text
Explain how to launch this SOMA mod in dev mode using the local config.
```

For scripting tasks, include the relevant map/script path or exact entity names when possible.

## Updating Wiki References

The skill includes local wiki references under:

```text
.codex/skills/hpl3-modder/references/wiki
```

The helper script in `scripts/mediawiki_export_to_md.ps1` converts a MediaWiki XML export into Markdown files. See:

```text
.codex/skills/hpl3-modder/scripts/README.md
```

Regenerate references when the source wiki changes or when you need broader local coverage.

## Publishing Notes

Before publishing to Git:

- Keep `SKILL.md` at `.codex/skills/hpl3-modder/SKILL.md`.
- Include the `references` folder if you want the skill to work without online lookup.
- Exclude generated temp output, local logs, game binaries, save files, and full SOMA asset folders unless you intentionally want them in the repository.
- Do not include copyrighted game assets unless you have the right to redistribute them.
- Keep examples focused on paths and scripts that are safe to share.

