# Findings

## 2026-06-29 - Task 3.x first `.slx` build

**Finding**:
- MATLAB R2025a SPS has `sps_lib/Power Grid Elements/Linear Transformer`, but no SPS `Ideal Transformer` block.
- The first integrated model runs with the near-ideal `Linear Transformer`, but `powergui` reports a near-singular matrix warning.
- The nominal run produced all required signals and passed same-leg gate-overlap checks, but `Vout` settled around 32 V instead of the 48 V target.

**Impact**:
- The `.slx` is usable for first waveform inspection and connection debugging.
- It should not yet be treated as a tuned nominal PSFB model.

**Resolution**:
- Kept the model in SPS using `Linear Transformer` rather than mixing domains.
- Recorded the voltage shortfall for the next debug/tuning task instead of hiding it with arbitrary ratio compensation.

## 2026-06-29 - Task 1.2 reference alignment

**Finding**:
- Existing reference drafts used older names such as `g_Q1`, `v_ab`, `v_sec`, `v_rect`, `v_out`, and `i_load`, and described the primary bridge too generically.

**Impact**:
- If left unchanged, Task 1.3 connection matrix and later scripts could diverge from the approved Task 1.1 interface.

**Resolution**:
- Rewrote the reference guides around the approved SPS MOSFET PSFB v1 architecture and the confirmed signal names.


## 2026-06-29 - Task 1.1 design correction

**Finding**:
- The earlier Task 1.1 document was written before enough technical discussion.

**Impact**:
- Design documents must be based on explicit user-confirmed technical decisions before becoming project references.

**Resolution**:
- Returned to Task 1.1 discussion, confirmed topology, control, simulation, and acceptance choices, then rewrote the design document from those confirmed decisions.


## 2026-06-29

### 当前项目状态

**发现内容**：
- 项目框架已经搭好。
- 当前还没有具体 PSFB 设计规格、连接矩阵、参数脚本或 `.slx` 模型。

**影响**：
- 可以先建立任务计划。
- 不能在未确认规格的情况下创建可信的 PSFB 功率级模型。

**解决方案**：
- 将第一个任务设为“确认 PSFB 系统规格”。
- 用户确认规格后，再生成设计文档和连接矩阵。

### Task 0.1 规格基线

**发现内容**：
- 用户选择教学/验证型路线。
- 初版规格采用 400 V 输入、48 V / 1 kW 输出、100 kHz 开关频率、开环移相控制。

**影响**：
- 后续可以先建立理想开关/理想二极管模型。
- 该基线适合观察 PSFB 信号链，不代表最终工程器件选型。

**解决方案**：
- 将默认规格写入 `docs/design-docs/2026-06-29-psfb-system-design.md`。
- 后续真实指标到位时，再替换为工程规格。

### Task 1.1/1.2 参考约束

**发现内容**：
- PSFB v1 的关键风险不是复杂控制，而是门极顺序、桥臂直通、变压器极性、整流方向和物理线悬空。

**影响**：
- 后续建模必须先冻结端口和连接矩阵，再创建 `.slx`。
- 连接审计需要成为进入下一阶段的硬门槛。

**解决方案**：
- 在设计文档中补充接口契约和验收检查。
- 新增 `component_properties_guide.md` 与 `api_operations_guide.md`，作为连接矩阵和模型搭建前置参考。
