# 交接：建立「变更/故障文档 + 交接文档」制度并固定下来

- 对应变更：[`ops/records/2026-12-12-records-convention/change.md`](change.md)

## 当前状态

- 制度已生效：`ops/README.md` 是唯一权威说明，索引表里 3 条记录
- 校验已生效：本地 `bash ops/scripts/check-records.sh`；CI `Records Check`
- 规则已写进 `AGENTS.md` 的「变更与故障记录（强制）」，后续 AI 会话会自动遵守
- App 代码与 Release 未受影响（本次纯文档）

## 关键入口

- 规则与索引：`ops/README.md`
- 模板：`ops/templates/change.md`、`ops/templates/handover.md`
- 新建记录：

  ```bash
  bash ops/scripts/new-record.sh 2026-12-12 "short-slug" "一句话标题"
  ```

- 校验：`bash ops/scripts/check-records.sh`（CI：`.github/workflows/records-check.yml`）
- 记录目录：`ops/records/<YYYY-MM-DD>-<slug>/{change.md,handover.md}`

## 决策与坑

1. **为什么不放 `docs/`**：`docs/` 是 docsify 站点，`deploy-docs.yaml` 会把整个目录发到 Cloudflare Pages 公网。内部交接记录不应公开，所以放仓库根部的 `ops/`。
2. **为什么 change 和 handover 分成两个文件**：两者的读者和寿命不同——change 是「这次发生了什么」的存档，写完基本不动；handover 是「现在怎么接手」的快照，会随状态更新。放一个文件里，更新 handover 时会顺手改掉历史。
3. **为什么 CI 只做格式校验，不强制 master push 带记录**：直接推 master 时阻断会把仓库搞红、影响正常出包；折中方案 = 格式必须过（硬性），「改了代码没写记录」只在 PR 里 warning。
4. **索引是手工维护的**：`check-records.sh` 只校验「目录名是否出现在 README」，不校验表格排版。新增记录时记得在表里加一行。
5. **`ops/` 会随 fork 公开**：记录里不要写 token、证书、内网地址。历史对话里出现过的 PAT 已建议轮换，不要在此复述。

## 待办与遗留

- [ ] 可选：加 `pre-commit` hook 自动跑 `check-records.sh`
- [ ] 可选：发 Release 时把最新记录的 `change.md` 摘要拼进 release notes（目前 notes 是 workflow 里手写的英文模板）
- [ ] 可选：`records-check` 增加「change.md 引用的 commit 是否存在于历史」的检查
- [ ] 制度本身变更时，记得同时更新 `ops/README.md`、`check-records.sh` 的小节列表、`AGENTS.md` 三处

## 接手先看什么

1. 读 `ops/README.md`（规则 + 索引）
2. 看最近一条记录 `ops/records/2026-12-11-rename-opfbark/`，了解 App 当前状态
3. 下次动手前先 `new-record.sh` 建目录，改完和代码同一个 commit 提交
