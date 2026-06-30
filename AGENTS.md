# AGENTS.md

## Project Scope

- This is a PSFB (phase-shifted full-bridge) MATLAB/Simulink/Simscape Electrical simulation project.
- Treat the repository root as the project root. `.claude/` is legacy template metadata, not the Codex instruction source.

## Read First

- Before executing a task, read `docs/plan/task_plan.md`.
- Read the relevant `folder_spec.yaml` before creating or moving files in any directory.
- For model, control, interface, or wiring work, also read any matching files in `docs/design-docs/`, `docs/connection_matrix/`, and `docs/reference/`.

## File Placement

- Design documents go in `docs/design-docs/YYYY-MM-DD-<topic>-design.md`.
- Interface and wiring specs go in `docs/connection_matrix/<Subsystem>_connections.md`.
- Top-level Simulink models go in `models/top_level_<feature>.slx`.
- Reusable subsystem models go in `models/subsystems/<SubsystemName>.slx`.
- MATLAB parameter scripts go in `scripts/config_*.m`; run scripts go in `scripts/run_*.m`; tests go in `tests/test_*.m`.
- Simulation outputs go in `workspace/`. Do not delete old models or discarded designs; move them to `archive/`.

## Simulink Rules

- Inspect existing docs, block paths, ports, signal names, and solver settings before editing a model.
- Keep physical and signal connections documented in connection matrix files.
- For every physical connection, verify both connected ports have valid, matching `LineHandle` values before moving to the next phase.
- Do not save a model after structural edits until update diagram and the smallest relevant simulation/check have passed, unless the user explicitly asks for an unsaved draft.

## Progress Tracking

- After meaningful work, update `docs/plan/progress.md`.
- After simulations, update `workspace/simulation_log.md`.
- Record important assumptions, defects, or design decisions in `docs/plan/findings.md`.
- In final replies, state what changed, how it was checked, and any verification gaps.
