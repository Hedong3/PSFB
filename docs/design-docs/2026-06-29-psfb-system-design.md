---
title: PSFB system design
date: 2026-06-29
status: approved
task: Task 1.1
---

# PSFB System Design

## 1. Scope

This document defines the v1 PSFB model architecture after discussion with the user. The v1 model is a teaching and waveform-verification model, not a final engineering device model.

Goals:
- Build an open-loop PSFB DC-DC model that can run and show the key waveform chain.
- Use Specialized Power Systems (`sps_lib`) with discrete `powergui`.
- Keep the main power circuit mostly expanded at the top level for readability.
- Keep parameters centralized for later replacement.

Non-goals for v1:
- No ZVS validation.
- No leakage inductance, magnetizing inductance, winding resistance, or detailed transformer parasitics.
- No synchronous rectification.
- No closed-loop PI voltage controller.
- No real device datasheet fitting.

## 2. Baseline Parameters

The model will load parameters from `scripts/config_psfb.m`.

| Name | Value | Notes |
| --- | ---: | --- |
| `Vin_nom` | `400` V | Ideal DC input bus |
| `Vout_nom` | `48` V | Nominal output target |
| `Pout_nom` | `1000` W | Nominal output power |
| `fsw` | `100e3` Hz | Switching frequency |
| `Ts_sw` | `1/fsw` | Switching period |
| `dead_time` | `200e-9` s | Bridge-leg dead time |
| `phase_shift` | `0.5` pu | Fixed open-loop initial phase shift |
| `Np_to_Ns` | `25/6` | Transformer turns ratio |
| `Rload` | `2.304` ohm | `Vout_nom^2/Pout_nom` |
| `Ts` | `Ts_sw/100` | SPS discrete simulation step |
| `simulation_stop_time` | `2e-3` s | Nominal run length |

MOSFET, `Lout`, and `Cout` parameters will also be variables. Their default values only need to support stable v1 waveform verification.

## 3. Architecture

The main model is `models/top_level_PSFB.slx`.

Top-level blocks:
- 400 V ideal DC source
- Four SPS MOSFET blocks as the primary full bridge
- Ideal Transformer
- Diode full-bridge rectifier
- LC output filter
- Resistive load
- Measurement blocks, scopes, and logged outputs
- Simulink logic blocks for gate generation
- Discrete `powergui`

The top level should stay visually direct: primary bridge, transformer, rectifier, filter, load, and measurement points should be visible without opening multiple nested model references.

## 4. Power Stage

Primary bridge:
- Use four SPS MOSFET blocks.
- Parameters are variableized, with near-ideal defaults.
- Gate names are `gate_Q1`, `gate_Q2`, `gate_Q3`, `gate_Q4`.

Gate naming:
- `Q1`: left leg high-side MOSFET
- `Q2`: left leg low-side MOSFET
- `Q3`: right leg high-side MOSFET
- `Q4`: right leg low-side MOSFET

Transformer:
- Use Ideal Transformer.
- Only `Np_to_Ns` is retained in v1.

Secondary rectifier:
- Use a diode full bridge.
- Do not use center-tapped or synchronous rectification in v1.

Output:
- Use LC output filter plus resistive load.
- `Lout` and `Cout` are variables with coarse teaching defaults.

## 5. Control

The v1 controller is open-loop fixed phase-shift control.

Implementation:
- Generate four gate signals with Simulink logic blocks such as `Clock`, `mod`, `Compare`, and logic operators.
- Use `phase_shift` and `dead_time` variables.
- Keep same-leg devices complementary with dead time.
- Do not implement PI voltage feedback in v1.

Measurement interfaces are retained so a later closed-loop task can use `Vout`, `Iout`, and `iLout`.

## 6. Signal Interfaces

Required logged or scoped signals:
- `gate_Q1`
- `gate_Q2`
- `gate_Q3`
- `gate_Q4`
- `v_primary`
- `v_secondary`
- `v_rectified`
- `iLout`
- `Vout`
- `Iout`

These names should be used consistently in scopes, To Workspace blocks, and later validation scripts.

## 7. Simulation

Simulation setup:
- Specialized Power Systems discrete mode.
- `powergui` set to discrete.
- Fixed step `Ts = Ts_sw/100`.
- Stop time `simulation_stop_time = 2e-3`.

First run flow:
1. Load `scripts/config_psfb.m`.
2. Update diagram.
3. Run nominal simulation.
4. Inspect gates, bridge output, transformer secondary, rectified voltage, output inductor current, and output voltage.

## 8. Acceptance Checks

Task 1.1 acceptance is design-document acceptance. Later model acceptance should use these checks:

- Update diagram completes.
- Same-leg MOSFETs are never on at the same time.
- Required measurement signals exist.
- Required measurement signals are finite.
- `Vout` is not NaN, divergent, or obviously inverted.
- Late-window `Vout` is in a reasonable neighborhood of 48 V for the open-loop teaching model.

If `Vout` is not close enough in v1, first adjust `phase_shift`, `Lout`, or `Cout`. Do not treat this as a closed-loop-controller issue until a closed-loop task exists.

## 9. Next Documents

The next design artifact should be the PSFB connection matrix. It should freeze port names, signal names, bridge-leg polarity, transformer polarity, rectifier direction, and measurement polarity before any `.slx` construction.
