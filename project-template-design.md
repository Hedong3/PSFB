# 仿真项目通用模板规范

**日期**：2026-05-22
**状态**：草案

---

## 1. 概述

本文档定义了一个通用的仿真项目模板，用于指导 AI Agent 快速搭建符合规范的仿真项目结构。

### 1.1 目标

- 为仿真类项目（MATLAB/Simulink、Python/scipy、Octave 等）提供统一的项目结构
- 通过 YAML 配置文件定义每个文件夹的内容规范
- 支持层级化的配置（外层刚性固定，次级可扩展）
- 通过文档驱动的设计文档体系确保项目可维护性

### 1.2 核心设计原则

1. **外层刚性，次级灵活** — 最外层目录固定，次级目录内容可配置
2. **每目录一规范** — 每个文件夹都有对应的 `folder_spec.yaml` 说明其用途和内容
3. **模板与配置分离** — 模板文件存放在 `docs/template/`，通过 `template` 字段引用
4. **文档驱动** — 通过设计文档、接口文档、参考文档组织项目知识
5. **模板命名区分** — 模板文件名以 `_template` 结尾，与实际项目文件区分

### 1.3 文件夹规范文件（folder_spec.yaml）字段定义

每个文件夹的 `folder_spec.yaml` 必须包含以下 6 个字段：

| 字段 | 说明 |
|------|------|
| `name` | 目录名 |
| `description` | 目录用途说明 |
| `subdirectories[]` | 子目录列表及其描述 |
| `files[]` | 该目录下的文件列表（name, description, purpose, required, template） |
| `naming_patterns` | 文件命名的正则或模式 |
| `constraints` | 该目录的约束条件 |

---

## 2. 外层目录结构（刚性）

所有仿真项目必须包含以下目录：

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

### 2.1 各目录用途

| 目录 | 用途 |
|------|------|
| `.claude/` | AI Agent 的配置文件和主模板定义 |
| `docs/` | 设计文档、接口文档、参考文档、计划文档、模板文件 |
| `models/` | 仿真模型文件（顶层模型放根目录，子系统放 subsystems/） |
| `scripts/` | 仿真脚本、参数配置脚本 |
| `tests/` | 单元测试和验证脚本 |
| `workspace/` | 仿真输出数据、波形文件、仿真日志 |
| `archive/` | 旧版本模型、废弃设计文档 |
| `subprojects/` | 子项目目录（引入时使用，默认空） |

---

## 3. 主配置文件

### 3.1 位置

`.claude/project_template.yaml`

### 3.2 内容结构

```yaml
name: simulation-project-template
version: 1.0.0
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

## 4. 模板文件列表

所有模板文件存放在 `docs/template/` 目录，文件名以 `_template` 结尾：

| 模板文件 | 实际生成文件 | 用途 |
|----------|--------------|------|
| `folder_spec_template.yaml` | `folder_spec.yaml` | folder_spec.yaml 的模板 |
| `task_plan_template.md` | `task_plan.md` | 任务卡片模板 |
| `progress_template.md` | `progress.md` | 执行记录模板 |
| `findings_template.md` | `findings.md` | 研究发现模板 |
| `connection_matrix_template.md` | `<Subsystem>_connections.md` | 接口文档模板（详细版） |
| `design_doc_template.md` | `<YYYY-MM-DD>-<topic>-design.md` | 设计文档模板 |
| `folder_structure_template.md` | `folder_structure.md` | 文件夹结构说明模板 |
| `simulation_log_template.md` | `simulation_log.md` | 仿真日志模板 |
| `archive_readme_template.md` | `archive/README.md` | 归档目录说明模板 |
| `subprojects_readme_template.md` | `subprojects/README.md` | 子项目目录说明模板 |

### 4.1 模板命名规则

- **模板文件**：`<name>_template.<ext>`
- **实际项目文件**：`<name>.<ext>`
- 例如：`task_plan_template.md` → `task_plan.md`

---

## 5. 各目录 folder_spec.yaml 规范

### 5.1 docs/ folder_spec.yaml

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

### 5.2 docs/design-docs/ folder_spec.yaml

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

### 5.3 docs/connection_matrix/ folder_spec.yaml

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

### 5.4 docs/reference/ folder_spec.yaml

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

### 5.5 docs/plan/ folder_spec.yaml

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
  - progress.md 每个会话结束后更新
  - findings.md 记录重要发现
```

### 5.6 docs/template/ folder_spec.yaml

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

### 5.7 models/ folder_spec.yaml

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

### 5.8 models/subsystems/ folder_spec.yaml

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

### 5.9 scripts/ folder_spec.yaml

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

### 5.10 tests/ folder_spec.yaml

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

### 5.11 workspace/ folder_spec.yaml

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

### 5.12 archive/ folder_spec.yaml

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

### 5.13 subprojects/ folder_spec.yaml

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

## 6. AI Agent 使用流程

### 6.1 新项目创建流程

1. **读取主配置**：读取 `.claude/project_template.yaml`
2. **创建外层目录**：按照刚性规范创建 8 个目录
3. **创建 folder_spec.yaml**：在各目录创建 folder_spec.yaml
4. **创建模板文件**：将 `docs/template/` 下的模板文件写入
5. **创建核心文档**：根据模板创建设计文档、计划文档

### 6.2 任务执行流程

1. **读取任务卡片**：从 `docs/plan/task_plan.md` 获取任务定义
2. **加载依赖文档**：根据 `reads` 字段加载所需设计文档
3. **读取 folder_spec.yaml**：了解相关目录的内容规范
4. **读取 template 字段**：找到对应的模板文件作为参考
5. **执行任务**：根据 `agent` 字段分配给合适的 Agent
6. **验证结果**：检查 `creates` 字段中的文件是否完整
7. **更新进度**：在 `docs/plan/progress.md` 记录完成情况

---

## 7. 附录

### 7.1 目录结构图

```
project/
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

### 7.2 folder_spec.yaml 字段检查清单

- [ ] `name`: 目录名
- [ ] `description`: 目录用途说明
- [ ] `subdirectories[]`: 子目录列表（每个包含 name, description）
- [ ] `files[]`: 文件列表（每个包含 name, description, purpose, required, template）
- [ ] `naming_patterns`: 命名规范
- [ ] `constraints`: 约束条件

### 7.3 模板文件命名规则

| 类型 | 命名规则 | 示例 |
|------|----------|------|
| 模板文件 | `<name>_template.<ext>` | `task_plan_template.md` |
| 实际项目文件 | `<name>.<ext>` | `task_plan.md` |

**规则**：模板文件以 `_template` 结尾，与实际项目文件区分，避免混淆。