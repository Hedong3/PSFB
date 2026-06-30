# Progress Log

## Session: 2026-06-29 Top-Level Signal Routing Cleanup

### Completed
- Converted all top-level Simulink signal consumers to local `Goto`/`From` routing in `models/top_level_PSFB.slx`.
- Updated `scripts/build_psfb_model.m` so regenerated models route gate and measurement signals through `Goto`/`From`.
- Updated `scripts/update_gate_routing_from_goto.m` to clean and rebuild all top-level signal routing.

### Notes
- SPS physical electrical wiring is unchanged.
- Scope and To Workspace consumers now receive signals only from `From_*` blocks.
- Latest verification result is `workspace/top_level_PSFB_results_20260629_203504.mat`.

## Session: 2026-06-29 Gate Routing Cleanup

### Completed
- Replaced direct `GateLogic -> Q1..Q4` gate wires with local `Goto`/`From` routing in `models/top_level_PSFB.slx`.
- Updated `scripts/build_psfb_model.m` so regenerated models use the same `Goto`/`From` gate routing.
- Added `scripts/update_gate_routing_from_goto.m` for this structural update.

### Notes
- Gate tags remain `gate_Q1`, `gate_Q2`, `gate_Q3`, and `gate_Q4`.
- Scope and To Workspace logging still use the same public signal names.
- The nominal simulation result after the cleanup is `workspace/top_level_PSFB_results_20260629_201454.mat`.

## Session: 2026-06-29 Task 3.x model build

### Completed
- Opened MATLAB Desktop with working directory `project_PSFB`.
- Created `scripts/build_psfb_model.m`.
- Created `models/top_level_PSFB.slx`.
- Ran `scripts/run_psfb_nominal.m` and saved a nominal result under `workspace/`.

### Notes
- Installed SPS library provides `Linear Transformer`, not an `Ideal Transformer` block. The build uses a near-ideal `Linear Transformer` to keep the model in SPS.
- Required output signals were present in the simulation output: `gate_Q1`, `gate_Q2`, `gate_Q3`, `gate_Q4`, `v_primary`, `v_secondary`, `v_rectified`, `iLout`, `Vout`, and `Iout`.
- Same-leg gate overlap checks passed for `Q1/Q2` and `Q3/Q4`.
- The first model runs, but `powergui` reports a near-singular matrix warning and the nominal output settles below 48 V. This needs the next tuning/debug task.

## Session: 2026-06-29 Task 2.2

### Completed
- Task 2.2 missing-model behavior confirmed with user.
- Created `scripts/run_psfb_nominal.m`.

### Notes
- The script loads `scripts/config_psfb.m`, targets `models/top_level_PSFB.slx`, and saves successful results under `workspace/`.
- Until the top-level model exists, it stops with `PSFB:MissingModel` instead of generating fake output.

## Session: 2026-06-29 Task 2.1

### Completed
- Task 2.1 parameter script scope confirmed with user.
- Created `scripts/config_psfb.m`.

### Notes
- The script keeps the confirmed v1 baseline parameters as adjustable MATLAB variables.
- Device values are near-ideal defaults for the first SPS build, not datasheet-level design values.

## Session: 2026-06-29 Task 1.3

### Completed
- Task 1.3 connection matrix granularity confirmed with user.
- Created `docs/connection_matrix/PSFB_connections.md`.

### Notes
- The matrix freezes logical node names, signal names, polarity, and connection relationships.
- Simulink handle values are intentionally left for post-build audit because no `.slx` model exists yet.


## Session: 2026-06-29 Task 1.2

### Completed
- Task 1.2 scope confirmed with user: only `component_properties_guide.md` and `api_operations_guide.md`.
- Rewrote both reference guides to match the confirmed Task 1.1 design.
- Updated Task 1.1 design document status to `approved`.

### Notes
- Reference guides now use `gate_Q1..gate_Q4`, `v_primary`, `v_secondary`, `v_rectified`, `iLout`, `Vout`, and `Iout`.
- Existing older aliases are no longer valid for new model outputs.


## Session: 2026-06-29 Task 1.1 review

### Completed
- Task 1.1 design discussion completed with user confirmation.
- Rewrote `docs/design-docs/2026-06-29-psfb-system-design.md` from the confirmed decisions.

### Confirmed Decisions
- v1 is an open-loop teaching/waveform-verification PSFB model.
- Use SPS discrete simulation with `powergui`, fixed step `Ts = Ts_sw/100`.
- Keep the main power circuit mostly expanded in `models/top_level_PSFB.slx`.
- Use four SPS MOSFETs, Ideal Transformer, diode full-bridge rectifier, LC output filter, and resistive load.
- Generate gates with Simulink logic blocks and keep `phase_shift` / `dead_time` parameterized.
- Acceptance is waveform visibility plus minimal numerical checks.


## Session: 2026-06-29 14:40

### Started
- 按项目框架顺序启动 PSFB 项目搭建流程。

### Completed
#### Task 1.1/1.2 文档推进
- 已扩展 `docs/design-docs/2026-06-29-psfb-system-design.md`，补充非目标、建模假设、接口契约、门极命名、测量、求解器建议、验收检查和参数管理。
- 已创建 `docs/reference/component_properties_guide.md`。
- 已创建 `docs/reference/api_operations_guide.md`。

#### Task 0.1 规格确认
- 用户选择教学/验证型路线。
- 已采用默认基线：400 V 输入、48 V / 1 kW 输出、100 kHz 开关频率、开环移相控制、200 ns 死区、二极管全桥整流、2.304 ohm 负载、2 ms 仿真时长。
- 已创建 `docs/design-docs/2026-06-29-psfb-system-design.md`。

#### 入口规则检查
- 已读取 `AGENTS.md`、`docs/plan/task_plan.md` 和 `docs/folder_structure.md`。
- 已确认当前项目尚无 PSFB 规格、设计文档、连接矩阵、MATLAB 脚本或 Simulink 模型。

#### 任务计划初始化
- 已将 `docs/plan/task_plan.md` 从空模板更新为 PSFB 项目阶段计划。
- 计划从规格确认开始，后续依次进行设计文档、参考约束、连接矩阵、脚本、模型、审计和仿真验证。

### Blocked
- 下一步进入 Task 1.3：编写 `docs/connection_matrix/PSFB_connections.md`。

### Notes
- PSFB 属于 DC-DC converter。当前可使用通用 Simulink power-electronics 工作流，先不引入三相逆变器专用假设。

---

## 历史决策记录

### 2026-06-29 - 项目流程
- 决策：先文档和规格确认，再搭建 Simulink 模型。
- 理由：PSFB 电压、功率、匝比、死区和负载参数会直接决定模型结构和元件参数，不能虚构。

### 2026-06-29 - 教学验证基线
- 决策：Task 0.1 采用教学/验证型开环 PSFB。
- 理由：先得到可运行、可观察波形的最小模型，再扩展到闭环控制或工程规格。
