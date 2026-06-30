# Component Properties Guide

## Purpose

This guide constrains the components and parameter names for the PSFB v1 teaching model. It follows `docs/design-docs/2026-06-29-psfb-system-design.md`.

v1 uses Specialized Power Systems (`sps_lib`) and prioritizes a runnable waveform model over detailed device accuracy.

## Source Of Truth

| Source | Role |
| --- | --- |
| `docs/design-docs/2026-06-29-psfb-system-design.md` | Confirmed v1 architecture |
| `scripts/config_psfb.m` | Parameter values once created |
| `docs/connection_matrix/PSFB_connections.md` | Final ports, polarity, and wiring once created |

## Component Set

| Area | v1 choice | Notes |
| --- | --- | --- |
| Input source | Ideal DC voltage source | `Vin_nom = 400 V` |
| Primary bridge | Four SPS MOSFET blocks | `Q1..Q4`, parameterized near-ideal defaults |
| Transformer | Ideal Transformer | Only `Np_to_Ns = 25/6` is active in v1 |
| Secondary rectifier | Diode full bridge | Four diode rectifier, no synchronous rectification |
| Output filter | LC filter | `Lout` and `Cout` are variables with coarse defaults |
| Load | Resistor | `Rload = 2.304 ohm` |
| Simulation utility | Discrete `powergui` | Fixed step `Ts = Ts_sw/100` |

Exact library block paths are verified during model construction. Do not hard-code an unavailable block path into scripts before inspecting the installed MATLAB libraries.

## Parameters

Required parameters:
- `Vin_nom`
- `Vout_nom`
- `Pout_nom`
- `fsw`
- `Ts_sw`
- `dead_time`
- `phase_shift`
- `Np_to_Ns`
- `Rload`
- `Lout`
- `Cout`
- `Ts`
- `simulation_stop_time`

MOSFET parameters should be variables, but v1 defaults should stay near-ideal. Do not add datasheet-only fields until a real device-modeling task exists.

## Naming

Switch names:
- `Q1`: left leg high-side MOSFET
- `Q2`: left leg low-side MOSFET
- `Q3`: right leg high-side MOSFET
- `Q4`: right leg low-side MOSFET

Required signal names:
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

Use these names in scopes, To Workspace blocks, logs, and validation scripts.

## Connection Matrix Requirements

The connection matrix must define:
- DC source polarity into the primary bridge.
- `Q1/Q2` and `Q3/Q4` bridge-leg positions.
- Primary bridge output node polarity for `v_primary`.
- Transformer primary and secondary polarity.
- Diode bridge orientation so `v_rectified` is positive.
- Output inductor current polarity for `iLout`.
- Load voltage and current polarity for `Vout` and `Iout`.

## Explicit v1 Exclusions

Do not include these in v1:
- leakage inductance
- magnetizing inductance
- winding resistance
- MOSFET output capacitance for ZVS
- diode reverse recovery
- synchronous rectifier MOSFETs
- closed-loop voltage PI controller
- load-step or line-step requirements
