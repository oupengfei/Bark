# 变更 / 故障记录制度（ops）

> **规则：每一次改动、每一次故障，都必须同时留下「变更文档」和「交接文档」，并在下面的索引表登记。**
> 这条规则已经写进 [`AGENTS.md`](../AGENTS.md)（强制），并由
> [`ops/scripts/check-records.sh`](scripts/check-records.sh) 与
> [`.github/workflows/records-check.yml`](../.github/workflows/records-check.yml) 校验。
> 没写记录 = 这次改动视为未完成。

## 目录约定

```
ops/
├── README.md                     ← 本文件：规则 + 索引
├── templates/
│   ├── change.md                 ← 变更/故障文档模板
│   └── handover.md               ← 交接文档模板
├── scripts/
│   ├── new-record.sh             ← 脚手架
│   └── check-records.sh          ← 校验
└── records/
    └── YYYY-MM-DD-<slug>/
        ├── change.md             ← 这次改了什么、为什么、怎么验证、怎么回滚
        └── handover.md           ← 现在的状态、入口、坑、待办
```

一份记录 = 一个目录、两个文件。目录名即索引键：`日期-短横线英文 slug`。

## 什么时候必须写

- 代码、配置、依赖、工程文件（`.pbxproj` / `Info.plist`）的改动
- 工作流、构建脚本、发布流程的改动
- **故障**：构建失败、发布失败、线上异常、被取消的长时间排队 —— 要写时间线、根因、处置
- 只改 CI 而不改 App 的，也算改动

以下不算改动，不用写：纯排版修正、错别字、只改本条制度本身的索引行（制度变更本身要写）。

## 怎么写

```bash
# 1. 生成骨架
bash ops/scripts/new-record.sh 2026-12-12 "short-slug" "一句话标题"

# 2. 填 change.md（6 个小节）和 handover.md（5 个小节）

# 3. 在下面索引表加一行

# 4. 自查
bash ops/scripts/check-records.sh
```

要求：

1. **同一次提交**里带上记录，不允许「回头补」；PR 也一样。
2. change.md 写「事」：背景 → 改动 → 影响 → 验证 → 风险与回滚 → 关联。
3. handover.md 写「人」：让没参与过的人（或下一个 AI 会话）不读历史对话就能接手。
4. 验证要可复现：写命令、run id、产物核对项；没验证的写「未验证 + 原因」。
5. 不要在记录里写任何密钥、token、证书内容。

## 索引

| 日期 | 记录 | 类型 | 摘要 | 关联 |
|---|---|---|---|---|
| 2026-12-11 | [2026-12-11-ipa-ci](records/2026-12-11-ipa-ci/change.md) | 构建 | 新增 GitHub Actions 构建未签名 IPA 并自动发布 Release | `3584f08`…`6560d05`、release `v1.0.0-build.1.9` |
| 2026-12-11 | [2026-12-11-rename-opfbark](records/2026-12-11-rename-opfbark/change.md) | 功能 | App 改名 opfbark，移除设置页捐赠列表与恢复订阅 | `7efc866`、`3cf7504`、release `v1.0.0-build.1.11` |
| 2026-12-12 | [2026-12-12-records-convention](records/2026-12-12-records-convention/change.md) | 文档 | 建立变更/故障记录与交接文档制度（本文件） | 本次提交 |
