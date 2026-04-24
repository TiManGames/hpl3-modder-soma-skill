---
name: hpl3-modder
description: Assist with HPL3 Engine modding for SOMA, with emphasis on AngelScript, .hps debugging/refactoring, entity callback behavior, and tracing map/script dependencies when visible behavior does not match fired callbacks. Use when the user asks for script writing, debugging, or mapping behavior to hps_api.hps, local .hps examples, and HPL3 APIs. For non-scripting requests such as mod config, map creation, editor workflow, or pipeline setup, rely on wiki documentation and ask for more information instead of guessing when information is missing or uncertain.
---

# HPL3 Modder

Follow this workflow every time.

## 1) Classify request type

- Treat the task as `scripting` when it involves AngelScript, `.hps` logic, callbacks, entities, script errors, or code changes.
- Treat the task as `non-scripting` when it involves config files, map creation, editor usage, assets, packaging, or general pipeline questions.

## 2) Mandatory pre-coding source pass

- Read [local-scripting-sources.md](references/local-scripting-sources.md).
- Read the AgnelScript Fundementals Guide and Scripting Guide under wiki/hpl3/scripting!!!
- For scripting changes, read [scripting-behavior-checklist.md](references/scripting-behavior-checklist.md) before editing.
- Read relevant `.hps` files (mostly under `/maps`) before writing script code.
- Do not start coding before this source pass is complete.

## 3) Scripting task rules

- Base script answers on local source files first.
- Match function names and parameter usage to local API definitions.
- Keep naming and callback patterns consistent with nearby map scripts.
- When creating a custom area or entity type, complete both runtime and editor registration:
  - For custom area types, add the `.hps` area script, register a matching `<AreaType>` in the mod's `config/EntityTypes.cfg`, and add a matching editor class in `editor/userclasses/AreaClasses.def` so the Level Editor can display and place it.
  - For custom entity, prop, agent, or critter types, add the script/model setup, register the matching type in the mod's `config/EntityTypes.cfg`, and update the appropriate editor user class definition, usually `editor/userclasses/EntityClasses.def`, so the editor can display and place it.
  - Keep the type name, script file, script class, editor class name, and map-side `AreaType`/entity type values exactly aligned. If the mod has no `config/EntityTypes.cfg`, create a mod-local copy based on the stock `config/EntityTypes.cfg` and edit that copy.
- When the user asks for a module or reusable cross-map behavior, follow the user-module workflow instead of putting the behavior in a map script:
  - Read `references/wiki/HPL3/Scripting/User Modules Overview.md` and relevant stock files under `script/modules/`, `script/helpers/`, and `config/Modules.cfg`.
  - Put runtime behavior in a module script, conventionally `script/modules/*Handler.hps`, using `iScrUserModule` and `iScrUserModule_Interface`.
  - Register the module in the mod's `config/Modules.cfg` with a unique ID, and ensure the mod's `resources.cfg` includes `/script`.
  - Expose map-facing calls through a helper file, conventionally `script/helpers/helper_*.hps`, instead of calling raw `cScript_*` functions directly from maps.
  - Keep map edits limited to intentional per-map configuration or helper calls; do not embed reusable module state/update logic in `.hps` map files.
- When changing behavior for an existing entity, area, item, or copied map, trace the complete existing behavior for the exact object names across `.map`, `.hps`, and references before simplifying it.
- Prefer proven local behavior sequences over single API calls when existing scripts use timers, forces, impulses, state variables, helper callbacks, sounds, effects, or map/user-variable setup to make the behavior work.
- If a script callback appears to fire but the visible result may depend on physics, animation, entity variables, or saved map state, verify those dependencies before calling the task complete.
- If local sources do not settle behavior, consult wiki documentation.
- If behavior is still unclear, ask the user for missing context instead of guessing.

## 4) Non-scripting task rules

- Use wiki documentation as the primary source of truth for config, mapping, and pipeline guidance.
- Follow [wiki-guidance.md](references/wiki-guidance.md) for coverage and uncertainty handling.
- If relevant wiki information is unavailable, ask for more details and do not fabricate an answer.

## 5) Output requirements

- Distinguish documented facts from assumptions.
- Cite exact local file paths used for script conclusions.
- State when guidance is wiki-based for non-scripting responses.
- Ask concise follow-up questions when required inputs are missing.
