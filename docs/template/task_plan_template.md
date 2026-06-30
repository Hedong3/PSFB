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
