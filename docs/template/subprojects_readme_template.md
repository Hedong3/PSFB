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
