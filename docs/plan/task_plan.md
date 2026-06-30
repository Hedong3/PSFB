# Task Plan

## 任务卡片列表

---

## Phase 0: 项目输入确认

### Task 0.1: 确认 PSFB 系统规格

```yaml
---
task: 确认 PSFB 系统规格
goal: 收集建模前必须明确的输入、输出、功率、频率、控制和仿真要求
reads:
  - AGENTS.md
  - docs/folder_structure.md
creates:
  - docs/design-docs/2026-06-29-psfb-system-design.md
params:
  - project_mode: 教学/验证型
  - Vin_nom: 400 V
  - Vin_range: [400, 400] V
  - Vout_nom: 48 V
  - Pout_nom: 1000 W
  - fsw: 100 kHz
  - transformer_ratio: Np:Ns = 25:6
  - control_mode: 开环移相控制
  - phase_shift: 0.5 pu
  - dead_time: 200 ns
  - secondary_rectifier: 二极管全桥整流
  - load: Rload = 2.304 ohm
  - model_fidelity: 理想开关/理想二极管优先
  - simulation_stop_time: 2 ms
blockedBy: []
parallelWith: []
agent: design
---
```

## 详细说明

已采用教学/验证型默认规格。后续若用户给出真实指标，再按工程规格替换该基线。

---

## Phase 1: 设计文档和参考约束

### Task 1.1: 编写 PSFB 系统设计文档

```yaml
---
task: 编写 PSFB 系统设计文档
goal: 定义拓扑、子系统划分、信号流、仿真场景和调试清单
reads:
  - docs/template/design_doc_template.md
  - docs/design-docs/2026-06-29-psfb-system-design.md
creates:
  - docs/design-docs/2026-06-29-psfb-system-design.md
params: []
blockedBy: [Task 0.1]
parallelWith: []
agent: design
---
```

### Task 1.2: 建立建模参考文档

```yaml
---
task: 建立建模参考文档
goal: 补齐元件选型和 Simulink/Simscape 物理连线操作约束
reads:
  - docs/reference/folder_spec.yaml
creates:
  - docs/reference/component_properties_guide.md
  - docs/reference/api_operations_guide.md
params: []
blockedBy: [Task 0.1]
parallelWith: [Task 1.1]
agent: design
---
```

### Task 1.3: 编写 PSFB 连接矩阵

```yaml
---
task: 编写 PSFB 连接矩阵
goal: 定义主桥、变压器、整流、输出滤波、负载、控制和测量接口
reads:
  - docs/template/connection_matrix_template.md
  - docs/design-docs/2026-06-29-psfb-system-design.md
  - docs/reference/component_properties_guide.md
  - docs/reference/api_operations_guide.md
creates:
  - docs/connection_matrix/PSFB_connections.md
params: []
blockedBy: [Task 1.1, Task 1.2]
parallelWith: []
agent: design
---
```

---

## Phase 2: 参数和脚本

### Task 2.1: 编写参数配置脚本

```yaml
---
task: 编写参数配置脚本
goal: 将 PSFB 规格和可调参数集中到 MATLAB 配置脚本
reads:
  - docs/design-docs/2026-06-29-psfb-system-design.md
  - scripts/folder_spec.yaml
creates:
  - scripts/config_psfb.m
params: []
blockedBy: [Task 1.3]
parallelWith: []
agent: build
---
```

### Task 2.2: 编写仿真运行脚本

```yaml
---
task: 编写仿真运行脚本
goal: 加载参数、运行顶层模型、保存结果并更新仿真输出路径
reads:
  - scripts/folder_spec.yaml
  - workspace/folder_spec.yaml
creates:
  - scripts/run_psfb_nominal.m
params: []
blockedBy: [Task 2.1]
parallelWith: []
agent: build
---
```

---

## Phase 3: Simulink 模型搭建

### Task 3.1: 搭建移相控制子系统

```yaml
---
task: 搭建移相控制子系统
goal: 生成四路互补门极信号并保留死区/移相参数接口
reads:
  - docs/connection_matrix/PSFB_connections.md
  - docs/reference/api_operations_guide.md
creates:
  - models/subsystems/PhaseShiftControl.slx
params: []
blockedBy: [Task 2.1]
parallelWith: []
agent: build
---
```

### Task 3.2: 搭建 PSFB 功率级子系统

```yaml
---
task: 搭建 PSFB 功率级子系统
goal: 建立主桥、变压器、二次侧整流、输出滤波和负载
reads:
  - docs/connection_matrix/PSFB_connections.md
  - docs/reference/component_properties_guide.md
  - docs/reference/api_operations_guide.md
creates:
  - models/subsystems/PSFBPowerStage.slx
params: []
blockedBy: [Task 2.1]
parallelWith: []
agent: build
---
```

### Task 3.3: 连接审计 - 子系统完成度验证

```yaml
---
task: 连接审计 - 子系统完成度验证
goal: 验证控制和功率级子系统端口连接完整，无悬空线，无 LineHandle 不匹配
reads:
  - docs/connection_matrix/PSFB_connections.md
creates: []
params: []
blockedBy: [Task 3.1, Task 3.2]
parallelWith: []
agent: build
---
```

### Task 3.4: 搭建顶层集成模型

```yaml
---
task: 搭建顶层集成模型
goal: 集成控制、功率级、测量、Scope 和 To Workspace 输出
reads:
  - docs/connection_matrix/PSFB_connections.md
  - docs/reference/api_operations_guide.md
creates:
  - models/top_level_PSFB.slx
params: []
blockedBy: [Task 3.3]
parallelWith: []
agent: build
---
```

### Task 3.5: 连接审计 - 顶层模型完成度验证

```yaml
---
task: 连接审计 - 顶层模型完成度验证
goal: 验证顶层模型端口连接完整，无悬空线，无 LineHandle 不匹配
reads:
  - docs/connection_matrix/PSFB_connections.md
creates: []
params: []
blockedBy: [Task 3.4]
parallelWith: []
agent: build
---
```

---

## Phase 4: 仿真验证

### Task 4.1: 运行标称工况仿真

```yaml
---
task: 运行标称工况仿真
goal: 验证门极、主桥输出、变压器侧、整流输出和负载电压电流
reads:
  - scripts/run_psfb_nominal.m
  - docs/connection_matrix/PSFB_connections.md
creates:
  - workspace/<model>_results_<yyyymmdd_HHMMSS>.mat
params: []
blockedBy: [Task 3.5]
parallelWith: []
agent: validate
---
```

### Task 4.2: 记录仿真结论

```yaml
---
task: 记录仿真结论
goal: 更新仿真日志、进度和关键发现
reads:
  - workspace/simulation_log.md
  - docs/plan/progress.md
  - docs/plan/findings.md
creates:
  - workspace/simulation_log.md
  - docs/plan/progress.md
  - docs/plan/findings.md
params: []
blockedBy: [Task 4.1]
parallelWith: []
agent: validate
---
```
