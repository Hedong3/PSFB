# API Operations Guide

## Purpose

This guide constrains later MATLAB/Simulink API work for the PSFB v1 model. It is a build-safety checklist, not a replacement for the connection matrix.

## Required Read Order

Before creating or editing a model, read:
1. `docs/design-docs/2026-06-29-psfb-system-design.md`
2. `docs/reference/component_properties_guide.md`
3. `docs/connection_matrix/PSFB_connections.md`
4. The relevant `folder_spec.yaml` for the target directory

Do not create `.slx` models before the connection matrix exists.

## Model Creation Order

1. Create or open `models/top_level_PSFB.slx`.
2. Add discrete `powergui`.
3. Add major power-chain blocks: DC source, MOSFET bridge, transformer, rectifier, LC filter, load.
4. Add gate-generation logic.
5. Add measurements and scopes/log outputs.
6. Wire the main power path.
7. Wire control and measurement signals.
8. Apply block parameters from `scripts/config_psfb.m`.
9. Run update diagram.
10. Run the smallest available structural or nominal simulation check.
11. Save only after checks pass, unless the user asks for an unsaved draft.

## SPS Simulation Settings

Required v1 settings:
- Specialized Power Systems discrete mode.
- `powergui` set to discrete.
- Fixed step `Ts = Ts_sw/100`.
- Stop time `simulation_stop_time = 2e-3`.

If solver errors occur, record the failing block path, parameter values, and exact error text before changing the model.

## Naming Rules

Gate signals:
- `gate_Q1`
- `gate_Q2`
- `gate_Q3`
- `gate_Q4`

Measurement signals:
- `v_primary`
- `v_secondary`
- `v_rectified`
- `iLout`
- `Vout`
- `Iout`

Do not introduce aliases such as `g_Q1`, `v_ab`, `v_sec`, `v_rect`, `v_out`, or `i_load` in new model outputs.

## Connection Audit

After wiring, audit at minimum:
- No unconnected required block ports.
- Same-leg gates do not overlap: `gate_Q1 & gate_Q2 == false`, `gate_Q3 & gate_Q4 == false`.
- Required signal names exist.
- `LineHandle` values are valid where Simulink exposes them.
- Transformer, rectifier, and measurement polarities match the connection matrix.

Use exact block paths in any audit output.

## Save Gate

Do not save a structurally edited model until:
- update diagram completes,
- required ports are connected,
- required signals exist,
- generated artifacts are ignored as generated artifacts,
- the current check result is recorded in `workspace/simulation_log.md` when a simulation has been run.

## Generated Artifacts

Do not treat these as source:
- `slprj/`
- `*.slxc`
- autosave files
- simulation cache files

Do not delete generated artifacts unless that cleanup is the explicit task.

## Prohibited Shortcuts

- Do not build from memory when a connection matrix exists.
- Do not use Scope-only wiring to hide missing signal names.
- Do not compensate for wrong polarity in downstream math.
- Do not save immediately after structural edits.
- Do not add closed-loop control, ZVS parasitics, or synchronous rectification during v1 model construction.
