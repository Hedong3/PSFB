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
