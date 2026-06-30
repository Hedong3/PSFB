# 仿真项目通用模板

**用途**：将此文件夹复制到空目录，让 AI Agent（Claude Code / Codex 等）读取此文件并执行，即可搭建完整的仿真项目框架。
**版本**：1.0.3 — 新增连接审计 Task 模板、调试清单、连接类型标注

---

## Codex 使用入口

Codex 进入本项目时，先读取根目录 `AGENTS.md` 作为项目级工作约定。

`.claude/project_template.yaml` 保留为模板元数据；具体任务仍以 `docs/plan/task_plan.md` 为入口，并按各目录的 `folder_spec.yaml` 放置文件。

---

## 第一步：创建目录结构

在当前目录创建以下文件夹：

```
.claude/
docs/
docs/design-docs/
docs/connection_matrix/
docs/reference/
docs/plan/
docs/template/
models/
models/subsystems/
scripts/
tests/
workspace/
archive/
archive/test_files/
archive/old_versions/
subprojects/
```

---

## 第二步：创建模板文件

按以下顺序创建文件。每个文件的内容已完整给出，AI 直接写入即可。

---

### 文件 1: .claude/project_template.yaml

```yaml
name: simulation-project-template
version: 1.0.3
description: 仿真项目通用模板

directories:
  - name: .claude
    description: AI Agent 配置和主模板
    required: true
  - name: docs
    description: 设计文档和规划文件
    required: true
  - name: models
    description: 仿真模型文件
    required: true
  - name: scripts
    description: 脚本和配置
    required: true
  - name: tests
    description: 测试脚本
    required: true
  - name: workspace
    description: 仿真输出和数据
    required: true
  - name: archive
    description: 旧版本备份
    required: true
  - name: subprojects
    description: 子项目目录
    required: false

naming:
  model_prefix: top_level_
  subsystem_prefix: ""
  config_prefix: config_
  test_prefix: test_
  run_script_prefix: run_

templates:
  folder_spec: docs/template/folder_spec_template.yaml
  task_plan: docs/template/task_plan_template.md
  progress: docs/template/progress_template.md
  findings: docs/template/findings_template.md
  connection_matrix: docs/template/connection_matrix_template.md
  design_doc: docs/template/design_doc_template.md
  folder_structure: docs/template/folder_structure_template.md
  simulation_log: docs/template/simulation_log_template.md
  archive_readme: docs/template/archive_readme_template.md
  subprojects_readme: docs/template/subprojects_readme_template.md
```

---

### 文件 2: docs/template/folder_spec_template.yaml

```yaml
name: <directory-name>
description: <directory-description>

subdirectories:
  - name: <subdir>
    description: <description>

files:
  - name: <filename>
    description: <file-description>
    purpose: |
      <purpose-text>
    required: true
    template: docs/template/<filename>_template

naming_patterns:
  <pattern-name>: "<pattern>"

constraints:
  - <constraint1>
```

---

### 文件 3: docs/template/task_plan_template.md

```markdown
# Task Plan

## 任务卡片列表

---

## Phase X: <阶段名>

### Task N: <任务名>

```yaml
---
task: <任务名>
goal: <任务目标>
reads:
  - <依赖文档>
  # ↑ 建模任务强制追加:
  #   - docs/reference/component_properties_guide.md（涉及元件选型时）
  #   - docs/reference/api_operations_guide.md（涉及 add_line/model_edit 时）
creates:
  - <输出文件>
params:
  - <参数名>: <参数值>
blockedBy: [<前置任务>]
parallelWith: [<可并行任务>]
agent: <执行者类型>
---
```

## 详细说明

### ⚠️ 操作前检查（涉及物理连线时必读）

- [ ] `docs/reference/api_operations_guide.md` §2 — 物理线是否已端口级清理？
- [ ] `docs/reference/api_operations_guide.md` §3 — 连线后是否验证 LH 配对？
- [ ] `docs/reference/component_properties_guide.md` §1 — 物理域是否全栈统一？

---

## 连接审计 Task 模板（每个建模/集成 Phase 末尾必须追加）

### Task N+1: 🔍 连接审计 — Phase X 完成度验证

```yaml
---
task: 连接审计 — Phase X 完成度验证
goal: 验证本 Phase 所有产出物的端口连接完整，无悬空线，无 LH 不匹配
reads:
  - <本 Phase 涉及的 connection_matrix 列表>
creates: []
params: []
blockedBy: [<本 Phase 所有前置 Task>]
parallelWith: []
agent: build
---
```

## 详细说明

### 信号域审计

对每个新建/修改的模型文件：

```matlab
% 所有 Outport 的源端有连线
% 所有 Inport 的目标端有连线
% G2_raw/G4_raw 等故意留空的端口标注豁免
```

### 物理域审计

对 connection_matrix 中标注"连线类型 = 物理"的每一对连接：

```matlab
pairs = {  % {块A, 端口类型, 编号, 块B, 端口类型, 编号}
    ...
};
failed = 0;
for k = 1:size(pairs,1)
    a=pairs{k,1}; pa=pairs{k,2}; na=pairs{k,3};
    b=pairs{k,4}; pb=pairs{k,5}; nb=pairs{k,6};
    
    try
        lh_a = get_param(get_param([m '/' a],'PortHandles').(pa)(na), 'Line');
    catch, lh_a = -1; end
    try
        lh_b = get_param(get_param([m '/' b],'PortHandles').(pb)(nb), 'Line');
    catch, lh_b = -1; end
    
    if lh_a <= 0 || lh_b <= 0 || lh_a ~= lh_b
        fprintf('❌ %s <-> %s: LH %d vs %d\n', a, b, lh_a, lh_b);
        failed = failed + 1;
    else
        fprintf('✅ %s <-> %s: LH=%d\n', a, b, lh_a);
    end
end

if failed > 0
    error('CONNECTION AUDIT FAILED: %d broken. Fix before next Phase.', failed);
end
```

## 验证标准

- [ ] 所有物理端口 LineHandle > 0（非悬空）
- [ ] 每对连接端口 LineHandle 相等（在同一 net 上）
- [ ] **审计不通过 = 硬阻止**——不得进入下一 Phase
- [ ] 发现僵尸 LineHandle？→ 执行端口级清理 → 重连 → 重新审计

---

## 依赖关系图规范

```
Phase N 的 Task                           Phase N+1 的 Task
─────────────────                         ─────────────────
Task N.1, N.2, N.3（并行）
         ↓
Task N.X  🔍 连接审计  ← 硬阻止
    → 不通过？→ 修复 → 重新审计
    → 通过？
         ↓
Task (N+1).1
```

**规则**：每个涉及建模或集成的 Phase 末尾必须有一个审计 Task，审计不通过则整个项目暂停在那个 Phase。
```

---

### 文件 4: docs/template/progress_template.md

```markdown
# Progress Log

## Session: YYYY-MM-DD HH:MM

### Started
- <任务开始>

### Completed
#### <子任务完成>
- <文件创建/修改>

### Blocked
- <阻塞任务>

### Notes
- <技术决策>
- <问题记录>

---

## 历史决策记录

### YYYY-MM-DD - <主题>
- 决策：<决策内容>
- 理由：<决策理由>
```

---

### 文件 5: docs/template/findings_template.md

```markdown
# Findings

## 发现日期

### <主题>

**发现内容**：
- <具体发现>

**影响**：
- <对项目的影响>

**解决方案**：
- <采用的解决方案>
```

---

### 文件 6: docs/template/connection_matrix_template.md

```markdown
# <子系统名> 连接规范

**日期**：YYYY-MM-DD
**状态**：草稿/已批准/已实现

---

## 1. 概述

<子系统功能描述>

### 功能说明

- <功能点1>
- <功能点2>
- <功能点3>

---

## 2. 输入接口

| 信号名 | 结构形态类 | 数值数据类 | 单位 | 说明 |
|--------|------------|------------|------|------|
| <input1> | <形态> | <数据类型> | <单位> | <描述> |

### <input1> 向量定义（可选）

| 索引 | 信号名 | 对应 |
|------|--------|------|
| (1) | <name> | <对应元件> |
| (2) | <name> | <对应元件> |

---

## 3. 输出接口

| 信号名 | 结构形态类 | 数值数据类 | 单位 | 说明 |
|--------|------------|------------|------|------|
| <output1> | <形态> | <数据类型> | <单位> | <描述> |

---

## 4. 全局参数

| 参数名 | 默认值 | 范围 | 单位 | 说明 |
|--------|--------|------|------|------|
| <param1> | <value> | <range> | <unit> | <desc> |

**说明**：全局参数为子系统级公共配置，不属于单一元件，如采样频率、开关频率、系统增益等。

---

## 5. 使用的 Simulink 库

- <库路径1>
- <库路径2>

---

## 6. 元件列表

### 6.1 元件列表

| 元件名称 | 块ID | 端口名 | 句柄类型 | 句柄值 |
|----------|------|--------|----------|--------|
| <element1> | <blk> | <port> | <handleType> | <handleValue> |

**字段说明**：
- **元件名称**：元件的命名，如 `Capacitor1`。当一个元件有多个端口时，仅在第一行填写，后续行可留空或用 `""` 表示
- **块ID**：Simulink 中该元件的 blk，通过读取元件信息获得，如 `blk_124`。当一个元件有多个端口时，仅在第一行填写
- **端口名**：端口名称，通过读取元件信息获得，如 `u1`、`y1`、`RConn1`、`LConn1`
- **句柄类型**：句柄类型，如 `Inport`、`Outport`、`RConn`、`LConn`
- **句柄值**：具体的句柄值，通过读取元件信息获得，如 `1634`

---

### 6.2 连接关系

| 源元件 | 源端口 | 目标元件 | 目标端口 | 连线类型 | 说明 |
|--------|--------|----------|----------|:---:|------|
| <srcElem> | <srcPort> | <tgtElem> | <tgtPort> | 信号 / 物理 | <desc> |

**字段说明**：
- **源元件/目标元件**：连接的两端
- **源端口/目标端口**：各自的端口名
- **连线类型**：
  - `信号`：Simulink 信号线（`->`），Outport 可驱动多目标，探针可自由追加
  - `物理`：sps_lib 物理连接（`<->`），**连线后必须验证 LineHandle 配对**
- **说明**：连接关系的描述

---

## 7. 拓扑结构

```
<ASCII 拓扑图>
```

### 信号说明

- <信号1>：<说明>
- <信号2>：<说明>

---

## 8. 元件参数

### <元件名>

| 参数名 | 默认值 | 范围 | 单位 | 说明 |
|--------|--------|------|------|------|
| <param1> | <value> | <range> | <unit> | <desc> |

**说明**：元件参数为各元件私有的配置参数，与全局参数区分。

---

## 9. 使用约束

### 初始化要求

- <要求1>

### 注意事项

- <注意1>

---

## 10. 参考文档

- <参考文档路径> — <说明>
```

---

### 文件 7: docs/template/design_doc_template.md

```markdown
# <标题>

**日期**：YYYY-MM-DD
**状态**：草案/已批准/已实现

---

## 1. 项目概述
### 1.1 背景
### 1.2 目标

## 2. 技术规格
### 2.1 系统参数
### 2.2 性能指标

## 3. 模型架构
### 3.1 子系统划分
### 3.2 信号流

## 4. 子系统详细规格
### 4.1 <子系统A>
### 4.2 <子系统B>

## 5. 仿真场景

## 6. 实现计划

## 7. 调试清单（按信号链逐级排查）

<!-- 当仿真输出异常时，按此清单从前往后排查 -->

| 级别 | 探测点 | 预期 | 异常时判断 |
|------|--------|------|-----------|
| 1 | SPWM 门极输出 | 0/1 toggling，占空比呈正弦变化 | SPWM 调制器故障 |
| 2 | 门极向量（Mux 输出） | 4 元素 [0/1, 0/1, 0/1, 0/1] | Mux 连线或端口顺序错误 |
| 3 | DC 母线电压 | 恒定 Vdc（±5%） | DC 源未供电或接线断开 |
| 4 | UB AC 输出（滤波前） | ±Vdc 双极性 PWM | UB 不切换或 DC 接线反 |
| 5 | 滤波器输出（负载两端） | 近正弦，V1≈ma×Vdc | 滤波器断开或衰减过强 |
```

---

### 文件 8: docs/template/folder_structure_template.md

```markdown
# 项目文件夹结构规范

## 一级目录

```
project/
├── .claude/              # AI Agent 配置和主模板配置
├── docs/                  # 设计文档和规划文件
├── models/                # 仿真模型文件
├── scripts/               # 脚本和配置
├── tests/                 # 测试脚本
├── workspace/             # 仿真输出和数据
├── archive/               # 旧版本备份
└── subprojects/           # 子项目目录（可选）
```

## 详细规范

### 1. docs/ — 设计文档

**存放内容**：
- 项目设计规格（design-docs/）
- 子系统接口文档（connection_matrix/）
- 参考知识（reference/）
- 规划文件（plan/）
- 模板文件（template/）

**子目录**：
- `docs/design-docs/` — 设计规格文档
- `docs/connection_matrix/` — 子系统信号接口和参数定义
- `docs/reference/` — 参考知识
- `docs/plan/` — 规划文件
- `docs/template/` — 模板文件

**文件命名**：
- 设计规格：`YYYY-MM-DD-<topic>-design.md`
- 连接矩阵：`<Subsystem>_connections.md`
- 参考文档：`<category>_<topic>.md`

### 2. models/ — Simulink 模型

**存放内容**：
- 主模型文件（top_level_*.slx）
- 子系统模块（subsystems/*.slx）

**子目录**：
- `models/subsystems/` — 可复用子模块

**文件命名**：
- 主模型：`top_level_<功能>.slx`
- 子系统：`<子系统名>.slx`

### 3. scripts/ — MATLAB 脚本

**存放内容**：
- 参数配置脚本（config_*.m）
- 仿真运行脚本（run_*.m）

**文件命名**：
- 配置：`config_<模块>.m`
- 运行：`run_<场景>.m`

### 4. tests/ — 测试脚本

**存放内容**：
- 单元测试脚本（test_*.m）

### 5. workspace/ — 仿真输出

**存放内容**：
- 仿真结果数据（.mat）
- 波形图片（.png）
- 仿真日志（simulation_log.md）

**文件命名**：
- 结果：`<模型名>_results_<yyyymmdd_HHMMSS>.mat`
- 波形：`<模型名>_<信号名>_<date>.png`
- 日志：`simulation_log.md`

### 6. archive/ — 版本归档

**存放内容**：
- 旧版本模型备份
- 废弃但需保留的设计

### 7. subprojects/ — 子项目目录

**存放内容**：
- 独立可运行的子项目文件夹

**说明**：
- 默认存在但为空
- 引入子项目后，内部结构与父项目一致
```

---

### 文件 9: docs/template/simulation_log_template.md

```markdown
# Simulation Log

| 日期 | 模型 | 仿真时间 | 参数 | 结论 |
|------|------|----------|------|------|

（仿真记录将在项目执行过程中添加）
```

---

### 文件 10: docs/template/archive_readme_template.md

```markdown
# Archive

## 目录说明

本目录用于存放旧版本文件和废弃设计。

## 子目录

- `test_files/` — 测试文件备份
- `old_versions/` — 旧版本模型备份

## 文件命名规范

- 备份文件：`<filename>_v<N>_<date>.<ext>`

## 约束

- 不删除任何文件，只移动到 archive
- 保持文件原名，便于识别
```

---

### 文件 11: docs/template/subprojects_readme_template.md

```markdown
# Subprojects

## 用途

本目录用于存放独立可运行的子项目。

## 说明

- 默认存在但为空
- 引入子项目后，子项目内部结构与父项目完全一致
- 通过 `docs/projects_index.md` 被父项目引用

## 子项目结构

```
subprojects/<子项目名>/
├── CLAUDE.md
├── docs/
│   ├── design-docs/
│   ├── connection_matrix/
│   ├── reference/
│   └── plan/
├── models/
│   └── subsystems/
├── scripts/
├── tests/
└── workspace/
```

## 约束

- 子项目内部结构与父项目一致
- 通过父项目的 docs/projects_index.md 索引
```

---

## 第三步：创建各目录的 folder_spec.yaml

---

### docs/folder_spec.yaml

```yaml
name: docs
description: 设计文档、接口文档、参考文档、计划文档、模板文件

subdirectories:
  - name: design-docs
    description: 项目架构设计、方案设计文档
  - name: connection_matrix
    description: 子系统接口文档（输入输出信号定义）
  - name: reference
    description: 参考知识（原理、典型电路、库元件用法）
  - name: plan
    description: 规划文件（任务卡片、进度、发现）
  - name: template
    description: 模板文件

files:
  - name: folder_structure.md
    description: 项目文件夹结构说明文档
    purpose: |
      说明项目各目录的用途和规范
      AI 和人类开发者阅读此文件了解项目整体结构
    required: true
    template: docs/template/folder_structure_template.md

  - name: simulink_design_conventions.md
    description: Simulink 建模规范
    purpose: |
      定义 Simulink 建模时的命名规范、端口类型、信号类型等
      创建任何 Simulink 模型前必须阅读此文档
    required: false

naming_patterns:
  design_doc: "YYYY-MM-DD-<topic>-design.md"
  connection_doc: "<Subsystem>_connections.md"
  reference_doc: "<category>_<topic>.md"
  plan_file: "<plan_type>.md"

constraints:
  - 所有 .md 文件使用 UTF-8 编码
  - 设计文档必须包含 YAML front-matter
  - 接口文档必须包含输入输出接口定义
```

---

### docs/design-docs/folder_spec.yaml

```yaml
name: design-docs
description: 项目架构设计、方案设计文档

subdirectories: []

files:
  - name: <YYYY-MM-DD>-<topic>-design.md
    description: 设计文档
    purpose: |
      记录项目的架构设计、方案设计、技术决策
      每个设计文档对应一个独立的主题
    required: false
    template: docs/template/design_doc_template.md

naming_patterns:
  design_doc: "YYYY-MM-DD-<topic>-design.md"

constraints:
  - 文件名以日期开头，便于排序
  - 必须包含状态字段（草案/已批准/已实现）
  - 必须包含 YAML front-matter
```

---

### docs/connection_matrix/folder_spec.yaml

```yaml
name: connection_matrix
description: 子系统接口文档（输入输出信号定义）

subdirectories: []

files:
  - name: <Subsystem>_connections.md
    description: 子系统接口规范文档
    purpose: |
      定义每个子系统的输入输出接口、信号类型、参数配置
      AI 创建子系统前必须阅读此文档
    required: false
    template: docs/template/connection_matrix_template.md

naming_patterns:
  connection_doc: "<Subsystem>_connections.md"

constraints:
  - 必须包含输入输出接口表格
  - 必须包含信号类型和维度
  - 参数必须标注单位和默认值
  - 元件列表必须包含端口句柄信息
  - 必须包含拓扑结构图
```

---

### docs/reference/folder_spec.yaml

```yaml
name: reference
description: 参考知识（原理、典型电路、库元件用法）

subdirectories: []

files:
  - name: <category>_<topic>.md
    description: 参考文档
    purpose: |
      记录领域知识、原理说明、典型电路、库元件用法
      作为 AI 执行任务时的参考依据
    required: false

naming_patterns:
  reference_doc: "<category>_<topic>.md"

constraints:
  - 必须标注参考来源和可靠性等级
  - 典型参数应给出数值范围
```

---

### docs/plan/folder_spec.yaml

```yaml
name: plan
description: 规划文件（任务卡片、进度、发现）

subdirectories: []

files:
  - name: task_plan.md
    description: 任务卡片和待办清单
    purpose: |
      定义项目的任务卡片，每个任务包含目标、依赖、验证标准
      AI 根据此文件执行任务并更新状态
    required: true
    template: docs/template/task_plan_template.md

  - name: progress.md
    description: 执行记录和变更日志
    purpose: |
      记录任务执行情况、遇到的问题、技术决策
      AI 完成每个任务后更新此文件
    required: true
    template: docs/template/progress_template.md

  - name: findings.md
    description: 研究发现和已知问题
    purpose: |
      记录研究过程中的发现、问题解决方案、经验教训
    required: true
    template: docs/template/findings_template.md

naming_patterns:
  task_plan: "task_plan.md"
  progress: "progress.md"
  findings: "findings.md"

constraints:
  - task_plan.md 必须定义所有任务卡片
  - 涉及物理建模/连线的 Task，reads 必须包含 docs/reference/api_operations_guide.md
  - 涉及元件选型的 Task，reads 必须包含 docs/reference/component_properties_guide.md
  - progress.md 每个会话结束后更新
  - findings.md 记录重要发现
```

---

### docs/template/folder_spec.yaml

```yaml
name: template
description: 模板文件

subdirectories: []

files:
  - name: folder_spec_template.yaml
    description: folder_spec.yaml 的模板
    purpose: |
      所有 folder_spec.yaml 文件的模板定义
    required: true
    template: docs/template/folder_spec_template.yaml

  - name: task_plan_template.md
    description: 任务卡片模板
    required: true
    template: docs/template/task_plan_template.md

  - name: progress_template.md
    description: 执行记录模板
    required: true
    template: docs/template/progress_template.md

  - name: findings_template.md
    description: 研究发现模板
    required: true
    template: docs/template/findings_template.md

  - name: connection_matrix_template.md
    description: 接口文档模板
    required: true
    template: docs/template/connection_matrix_template.md

  - name: design_doc_template.md
    description: 设计文档模板
    required: true
    template: docs/template/design_doc_template.md

  - name: folder_structure_template.md
    description: 文件夹结构说明模板
    required: true
    template: docs/template/folder_structure_template.md

  - name: simulation_log_template.md
    description: 仿真日志模板
    required: true
    template: docs/template/simulation_log_template.md

  - name: archive_readme_template.md
    description: 归档目录说明模板
    required: true
    template: docs/template/archive_readme_template.md

  - name: subprojects_readme_template.md
    description: 子项目目录说明模板
    required: true
    template: docs/template/subprojects_readme_template.md

naming_patterns:
  template_file: "<filename>_template"

constraints:
  - 模板文件用于供 AI 参考，生成实际项目文件
  - 所有模板文件必须存在于 docs/template/ 目录
  - 模板文件名以 _template 结尾以区分实际文件
```

---

### models/folder_spec.yaml

```yaml
name: models
description: 仿真模型文件

subdirectories:
  - name: subsystems
    description: 可复用子模块

files:
  - name: top_level_<功能>.slx
    description: 顶层集成模型
    purpose: |
      集成所有子系统，创建完整的仿真模型
      包含必要的观测模块（Scope, To Workspace）
    required: false

  - name: test_<被测模块>.slx
    description: 测试模型
    purpose: |
      独立测试某个子系统的功能
    required: false

naming_patterns:
  top_level: "top_level_*.slx"
  subsystem: "*.slx"
  test_model: "test_*.slx"

constraints:
  - 子系统文件应为 subsystem 类型（非 block diagram）
  - 顶层模型应包含所有必要的观测模块
  - 使用 Subsystem Reference 块引用外部 subsystem 文件
```

---

### models/subsystems/folder_spec.yaml

```yaml
name: subsystems
description: 可复用子模块

subdirectories: []

files:
  - name: <SubsystemName>.slx
    description: 子系统模块
    purpose: |
      实现特定功能的可复用模块
      每个子系统有明确的输入输出接口
    required: false

naming_patterns:
  subsystem: "*.slx"

constraints:
  - 文件名即为子系统名
  - 应包含清晰的输入输出端口
  - 物理连接使用 RConn/LConn
```

---

### scripts/folder_spec.yaml

```yaml
name: scripts
description: MATLAB 脚本和配置

subdirectories: []

files:
  - name: config_<模块>.m
    description: 参数配置脚本
    purpose: |
      定义仿真所需的参数（电感、电容、频率等）
      参数应定义为可调变量
    required: false

  - name: run_<场景>.m
    description: 仿真运行脚本
    purpose: |
      运行仿真并保存结果
    required: false

naming_patterns:
  config: "config_*.m"
  run_script: "run_*.m"
  tool_script: "<verb>_<noun>.m"

constraints:
  - 使用 UTF-8 编码
  - 使用 fullfile() 构建路径
  - 参数应定义为可调变量（避免硬编码）
```

---

### tests/folder_spec.yaml

```yaml
name: tests
description: 单元测试和验证脚本

subdirectories: []

files:
  - name: test_<被测模块>.m
    description: 单元测试脚本
    purpose: |
      测试某个模块的功能正确性
      使用 MATLAB unit test framework
    required: false

naming_patterns:
  test_script: "test_*.m"

constraints:
  - 使用 MATLAB unit test framework
  - 测试函数以 test_ 开头
```

---

### workspace/folder_spec.yaml

```yaml
name: workspace
description: 仿真输出和数据

subdirectories: []

files:
  - name: simulation_log.md
    description: 仿真日志索引
    purpose: |
      索引所有仿真结果文件
      记录仿真时间、参数、结论
    required: true
    template: docs/template/simulation_log_template.md

naming_patterns:
  results: "<model>_results_<yyyymmdd_HHMMSS>.mat"
  waveform: "<model>_<signal>_<date>.png"
  log: "simulation_log.md"

constraints:
  - 仿真结果按时间组织
  - 每次仿真后更新 simulation_log.md
```

---

### archive/folder_spec.yaml

```yaml
name: archive
description: 旧版本备份

subdirectories:
  - name: test_files
    description: 测试文件备份
  - name: old_versions
    description: 旧版本模型备份

files:
  - name: README.md
    description: 归档说明
    purpose: |
      说明归档目录的内容和用途
    required: true
    template: docs/template/archive_readme_template.md

  - name: <filename>_v<N>_<date>.slx
    description: 旧版本模型备份
    purpose: |
      保存模型的旧版本
      便于回溯和恢复
    required: false

naming_patterns:
  backup: "<filename>_v<N>_<date>.<ext>"

constraints:
  - 不删除任何文件，只移动到 archive
  - 保持文件原名，便于识别
```

---

### subprojects/folder_spec.yaml

```yaml
name: subprojects
description: 子项目目录

subdirectories: []

files:
  - name: README.md
    description: 子项目说明
    purpose: |
      说明子项目的用途和结构
    required: true
    template: docs/template/subprojects_readme_template.md

naming_patterns:
  readme: "README.md"

constraints:
  - 默认存在但为空
  - 引入子项目后，子项目内部结构与父项目一致
  - 通过 docs/projects_index.md 被父项目引用
```

---

## 执行完成

按以上步骤执行后，项目框架将包含：

```
project/
├── AGENTS.md
├── .claude/
│   └── project_template.yaml
├── docs/
│   ├── folder_structure.md
│   ├── folder_spec.yaml
│   ├── design-docs/
│   │   └── folder_spec.yaml
│   ├── connection_matrix/
│   │   └── folder_spec.yaml
│   ├── reference/
│   │   └── folder_spec.yaml
│   ├── plan/
│   │   ├── task_plan.md
│   │   ├── progress.md
│   │   ├── findings.md
│   │   └── folder_spec.yaml
│   └── template/
│       ├── folder_spec_template.yaml
│       ├── task_plan_template.md
│       ├── progress_template.md
│       ├── findings_template.md
│       ├── connection_matrix_template.md
│       ├── design_doc_template.md
│       ├── folder_structure_template.md
│       ├── simulation_log_template.md
│       ├── archive_readme_template.md
│       └── subprojects_readme_template.md
├── models/
│   ├── folder_spec.yaml
│   └── subsystems/
│       └── folder_spec.yaml
├── scripts/
│   └── folder_spec.yaml
├── tests/
│   └── folder_spec.yaml
├── workspace/
│   ├── simulation_log.md
│   └── folder_spec.yaml
├── archive/
│   ├── README.md
│   └── folder_spec.yaml
└── subprojects/
    ├── README.md
    └── folder_spec.yaml
```

此框架可直接用于新的仿真项目。AI Agent 在创建具体文件时，会读取 `folder_spec.yaml` 中的 `template` 字段来找到对应的模板文件作为参考。

**注意**：模板文件以 `_template` 结尾（如 `task_plan_template.md`），实际项目文件不带后缀（如 `task_plan.md`），两者不会混淆。
