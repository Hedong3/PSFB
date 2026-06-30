# PSFB Connections

**Date**: 2026-06-29
**Status**: pending user review
**Task**: Task 1.3

## 1. Overview

This document defines the logical connection matrix for the PSFB v1 model. It freezes node names, signal names, polarity, and required connections before `.slx` construction.

The model target is `models/top_level_PSFB.slx`.

v1 scope:
- SPS discrete PSFB teaching model.
- Four MOSFET primary bridge.
- Ideal Transformer.
- Diode full-bridge secondary rectifier.
- LC output filter and resistive load.
- Open-loop phase-shift gate generation.

## 2. Node Names

| Node | Domain | Meaning |
| --- | --- | --- |
| `DC_POS` | SPS electrical | Positive DC bus from input source |
| `DC_NEG` | SPS electrical | Negative DC bus from input source |
| `PRI_A` | SPS electrical | Left bridge midpoint |
| `PRI_B` | SPS electrical | Right bridge midpoint |
| `SEC_A` | SPS electrical | Transformer secondary terminal A |
| `SEC_B` | SPS electrical | Transformer secondary terminal B |
| `RECT_POS` | SPS electrical | Positive rectifier output before output inductor |
| `RECT_NEG` | SPS electrical | Rectifier negative output / output return |
| `OUT_POS` | SPS electrical | Filtered output positive terminal |
| `OUT_NEG` | SPS electrical | Filtered output return |

## 3. Input Interface

| Signal or parameter | Shape | Data type | Unit | Description |
| --- | --- | --- | --- | --- |
| `Vin_nom` | scalar parameter | double | V | DC input bus voltage |
| `phase_shift` | scalar parameter | double | pu | Open-loop phase shift command |
| `dead_time` | scalar parameter | double | s | Same-leg dead time |
| `fsw` | scalar parameter | double | Hz | Switching frequency |
| `Ts` | scalar parameter | double | s | SPS discrete simulation step |
| `simulation_stop_time` | scalar parameter | double | s | Nominal simulation stop time |

## 4. Output And Measurement Interface

| Signal | Shape | Data type | Unit | Description |
| --- | --- | --- | --- | --- |
| `gate_Q1` | scalar signal | boolean | 1 | Gate for left high-side MOSFET |
| `gate_Q2` | scalar signal | boolean | 1 | Gate for left low-side MOSFET |
| `gate_Q3` | scalar signal | boolean | 1 | Gate for right high-side MOSFET |
| `gate_Q4` | scalar signal | boolean | 1 | Gate for right low-side MOSFET |
| `v_primary` | scalar signal | double | V | `PRI_A - PRI_B` |
| `v_secondary` | scalar signal | double | V | `SEC_A - SEC_B` |
| `v_rectified` | scalar signal | double | V | `RECT_POS - RECT_NEG` |
| `iLout` | scalar signal | double | A | Output inductor current, positive from `RECT_POS` to `OUT_POS` |
| `Vout` | scalar signal | double | V | `OUT_POS - OUT_NEG` |
| `Iout` | scalar signal | double | A | Load current, positive from `OUT_POS` to `OUT_NEG` |

## 5. Global Parameters

| Parameter | Default | Range | Unit | Description |
| --- | ---: | --- | --- | --- |
| `Vin_nom` | `400` | positive | V | Nominal DC bus |
| `Vout_nom` | `48` | positive | V | Nominal output target |
| `Pout_nom` | `1000` | positive | W | Nominal output power |
| `fsw` | `100e3` | positive | Hz | Switching frequency |
| `Ts_sw` | `1/fsw` | positive | s | Switching period |
| `dead_time` | `200e-9` | `0 < dead_time < Ts_sw/2` | s | Gate dead time |
| `phase_shift` | `0.5` | `0..1` | pu | Fixed open-loop phase shift |
| `Np_to_Ns` | `25/6` | positive | 1 | Transformer turns ratio |
| `Rload` | `2.304` | positive | ohm | Resistive load |
| `Lout` | config value | positive | H | Output filter inductor |
| `Cout` | config value | positive | F | Output filter capacitor |
| `Ts` | `Ts_sw/100` | positive | s | Discrete simulation step |
| `simulation_stop_time` | `2e-3` | positive | s | Nominal run duration |

## 6. Simulink Libraries

Use Specialized Power Systems where available:
- `sps_lib` electrical sources
- `sps_lib` power electronics MOSFET / diode blocks
- `sps_lib` transformer blocks
- `sps_lib` measurements
- `powergui`
- Simulink logic, math, scope, and To Workspace blocks

Exact block paths are verified during model construction.

## 7. Element List

Pre-build note: actual block handles and `LineHandle` values do not exist until `.slx` construction. This table defines logical ports to be mapped to actual Simulink ports during Task 3.

| Element | Logical ports | Domain | Description |
| --- | --- | --- | --- |
| `powergui` | none | SPS utility | Discrete simulation utility |
| `GateLogic` | `gate_Q1..gate_Q4` | Simulink signal | Open-loop phase-shift gate generator |
| `VinDC` | `p`, `n` | SPS electrical | Ideal DC source |
| `Q1` | `D`, `S`, `G` | SPS electrical + signal | Left high-side MOSFET |
| `Q2` | `D`, `S`, `G` | SPS electrical + signal | Left low-side MOSFET |
| `Q3` | `D`, `S`, `G` | SPS electrical + signal | Right high-side MOSFET |
| `Q4` | `D`, `S`, `G` | SPS electrical + signal | Right low-side MOSFET |
| `T1` | `pri_p`, `pri_n`, `sec_p`, `sec_n` | SPS electrical | Ideal Transformer |
| `D1` | `A`, `K` | SPS electrical | Rectifier diode from `SEC_A` to `RECT_POS` |
| `D2` | `A`, `K` | SPS electrical | Rectifier diode from `SEC_B` to `RECT_POS` |
| `D3` | `A`, `K` | SPS electrical | Rectifier diode from `RECT_NEG` to `SEC_A` |
| `D4` | `A`, `K` | SPS electrical | Rectifier diode from `RECT_NEG` to `SEC_B` |
| `Lout` | `p`, `n` | SPS electrical | Output filter inductor |
| `Cout` | `p`, `n` | SPS electrical | Output filter capacitor |
| `Rload` | `p`, `n` | SPS electrical | Resistive load |
| `MeasPrimary` | `p`, `n`, `y` | SPS electrical + signal | Measures `v_primary` |
| `MeasSecondary` | `p`, `n`, `y` | SPS electrical + signal | Measures `v_secondary` |
| `MeasRectified` | `p`, `n`, `y` | SPS electrical + signal | Measures `v_rectified` |
| `MeasLoutCurrent` | `p`, `n`, `y` | SPS electrical + signal | Measures `iLout` |
| `MeasVout` | `p`, `n`, `y` | SPS electrical + signal | Measures `Vout` |
| `MeasIout` | `p`, `n`, `y` | SPS electrical + signal | Measures `Iout` |
| `Scope` | inputs | Simulink signal | Visual waveform inspection |
| `ToWorkspace` | inputs | Simulink signal | Logged outputs |

## 8. Physical Connection Matrix

### 8.1 DC Bus And Primary Bridge

| Source element | Source port | Target element | Target port | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `VinDC` | `p` | `DC_POS` | node | physical | Positive DC bus |
| `VinDC` | `n` | `DC_NEG` | node | physical | Negative DC bus |
| `Q1` | `D` | `DC_POS` | node | physical | Left high-side drain to positive bus |
| `Q1` | `S` | `PRI_A` | node | physical | Left midpoint |
| `Q2` | `D` | `PRI_A` | node | physical | Left low-side drain to midpoint |
| `Q2` | `S` | `DC_NEG` | node | physical | Left low-side source to negative bus |
| `Q3` | `D` | `DC_POS` | node | physical | Right high-side drain to positive bus |
| `Q3` | `S` | `PRI_B` | node | physical | Right midpoint |
| `Q4` | `D` | `PRI_B` | node | physical | Right low-side drain to midpoint |
| `Q4` | `S` | `DC_NEG` | node | physical | Right low-side source to negative bus |

### 8.2 Transformer

| Source element | Source port | Target element | Target port | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `PRI_A` | node | `T1` | `pri_p` | physical | Primary dotted terminal |
| `PRI_B` | node | `T1` | `pri_n` | physical | Primary return terminal |
| `T1` | `sec_p` | `SEC_A` | node | physical | Secondary dotted terminal |
| `T1` | `sec_n` | `SEC_B` | node | physical | Secondary return terminal |

### 8.3 Diode Bridge Rectifier

| Source element | Source port | Target element | Target port | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `SEC_A` | node | `D1` | `A` | physical | AC terminal A to upper diode anode |
| `D1` | `K` | `RECT_POS` | node | physical | Upper diode to rectifier positive |
| `SEC_B` | node | `D2` | `A` | physical | AC terminal B to upper diode anode |
| `D2` | `K` | `RECT_POS` | node | physical | Upper diode to rectifier positive |
| `RECT_NEG` | node | `D3` | `A` | physical | Rectifier negative to lower diode anode |
| `D3` | `K` | `SEC_A` | node | physical | Lower diode cathode to AC terminal A |
| `RECT_NEG` | node | `D4` | `A` | physical | Rectifier negative to lower diode anode |
| `D4` | `K` | `SEC_B` | node | physical | Lower diode cathode to AC terminal B |

### 8.4 Output Filter And Load

| Source element | Source port | Target element | Target port | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `RECT_POS` | node | `MeasLoutCurrent` | `p` | physical | Series current measurement entry |
| `MeasLoutCurrent` | `n` | `Lout` | `p` | physical | Positive current into output inductor |
| `Lout` | `n` | `OUT_POS` | node | physical | Filtered output positive node |
| `RECT_NEG` | node | `OUT_NEG` | node | physical | Output return node |
| `Cout` | `p` | `OUT_POS` | node | physical | Output capacitor positive |
| `Cout` | `n` | `OUT_NEG` | node | physical | Output capacitor return |
| `OUT_POS` | node | `MeasIout` | `p` | physical | Series load current measurement entry |
| `MeasIout` | `n` | `Rload` | `p` | physical | Positive current into load |
| `Rload` | `n` | `OUT_NEG` | node | physical | Load return terminal |

## 9. Control Signal Matrix

| Source element | Source port | Target element | Target port | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `GateLogic` | `gate_Q1` | `Q1` | `G` | signal | Left high-side gate |
| `GateLogic` | `gate_Q2` | `Q2` | `G` | signal | Left low-side gate |
| `GateLogic` | `gate_Q3` | `Q3` | `G` | signal | Right high-side gate |
| `GateLogic` | `gate_Q4` | `Q4` | `G` | signal | Right low-side gate |

## 10. Measurement Matrix

| Measurement | Positive port | Negative port | Output signal | Type | Description |
| --- | --- | --- | --- | :---: | --- |
| `MeasPrimary` | `PRI_A` | `PRI_B` | `v_primary` | physical + signal | Primary bridge output voltage |
| `MeasSecondary` | `SEC_A` | `SEC_B` | `v_secondary` | physical + signal | Transformer secondary voltage |
| `MeasRectified` | `RECT_POS` | `RECT_NEG` | `v_rectified` | physical + signal | Rectifier output voltage |
| `MeasLoutCurrent` | `RECT_POS` | `Lout.p` | `iLout` | physical + signal | Positive current into `Lout` |
| `MeasVout` | `OUT_POS` | `OUT_NEG` | `Vout` | physical + signal | Load voltage |
| `MeasIout` | `OUT_POS` | `Rload.p` | `Iout` | physical + signal | Positive current into load |

Each measurement output must feed both Scope inspection and a logged signal path.

## 11. Topology

```text
DC_POS ---- Q1 ---- PRI_A ---- T1 pri_p
  |                    |
  |                   Q2
  |                    |
DC_NEG ----------------+

DC_POS ---- Q3 ---- PRI_B ---- T1 pri_n
  |                    |
  |                   Q4
  |                    |
DC_NEG ----------------+

T1 sec_p = SEC_A ---- D1 ---> RECT_POS <--- D2 ---- SEC_B = T1 sec_n
T1 sec_p = SEC_A <--- D3 ---- RECT_NEG ---- D4 ---> SEC_B = T1 sec_n

RECT_POS ---- MeasLoutCurrent ---- Lout ---- OUT_POS ---- MeasIout ---- Rload ---- OUT_NEG
                                             |                          |
                                            Cout -----------------------|
RECT_NEG -------------------------------------- OUT_NEG
```

## 12. Polarity Rules

| Signal | Positive reference | Negative reference | Rule |
| --- | --- | --- | --- |
| `v_primary` | `PRI_A` | `PRI_B` | Positive when left midpoint is above right midpoint |
| `v_secondary` | `SEC_A` | `SEC_B` | Follows transformer dotted-terminal convention |
| `v_rectified` | `RECT_POS` | `RECT_NEG` | Must be nonnegative apart from numerical switching artifacts |
| `iLout` | `RECT_POS` to `OUT_POS` | opposite direction | Positive into output inductor |
| `Vout` | `OUT_POS` | `OUT_NEG` | Positive load voltage |
| `Iout` | `OUT_POS` to `OUT_NEG` | opposite direction | Positive load current |

## 13. Audit Requirements

Before saving the built `.slx`, verify:
- `gate_Q1` and `gate_Q2` are never true at the same time.
- `gate_Q3` and `gate_Q4` are never true at the same time.
- All required measurement signals exist with exact names.
- No required SPS electrical port is left unconnected.
- Physical connections expose valid `LineHandle` values where Simulink provides them.
- Transformer and measurement polarity match this document.
- Rectifier output polarity makes `v_rectified = RECT_POS - RECT_NEG`.
- Current measurement blocks are in series; do not add a direct bypass around `MeasLoutCurrent` or `MeasIout`.

## 14. References

- `docs/design-docs/2026-06-29-psfb-system-design.md`
- `docs/reference/component_properties_guide.md`
- `docs/reference/api_operations_guide.md`
