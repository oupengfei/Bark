# 变更：建立「变更/故障文档 + 交接文档」制度并固定下来

- 日期：2026-12-12
- 类型：文档
- 关联：本次提交；`.github/workflows/records-check.yml`；`ops/scripts/check-records.sh`

## 背景与目标

前两次改动（搭 IPA 流水线、改名+去捐赠）的经验只存在于对话记录里：坑位、命令、为什么这么选，换个人或换一个 AI 会话就得重新踩一遍。

要求：**每次改动或故障都写变更文档和交接文档，并且把这件事固定成规则**，不靠人记。

目标：

1. 有固定位置、固定命名、固定小节的记录
2. 有模板和脚手架，写起来不费劲
3. 有校验（本地脚本 + CI），漏写能被发现
4. 规则写进 `AGENTS.md`，后续任何 AI 会话都会看到

## 改动内容

- 新增 `ops/` 目录（**不放进 `docs/`**，因为 `docs/` 会被 `deploy-docs.yaml` 发布到 Cloudflare Pages 公网）
  - `ops/README.md`：制度说明 + 索引表
  - `ops/templates/change.md`、`ops/templates/handover.md`：两份模板，各含固定小节
  - `ops/scripts/new-record.sh`：按 `日期 + slug + 标题` 生成记录骨架
  - `ops/scripts/check-records.sh`：校验目录命名、两份文件是否存在、固定小节是否齐全、是否登记索引
  - `ops/records/2026-12-11-ipa-ci/`、`ops/records/2026-12-11-rename-opfbark/`：回填前两次改动
  - `ops/records/2026-12-12-records-convention/`：本次改动自身
- 新增 `.github/workflows/records-check.yml`：push / PR 时跑校验；PR 中若改了代码但没有新增记录，输出 warning（不阻断）
- `AGENTS.md`：新增「变更与故障记录（强制）」一节，明确「没写记录 = 改动未完成」

## 影响范围

- 只影响协作流程与 CI，**不影响 App 源码与构建产物**，因此本次不重新出包
- 新增两条 CI 检查（ubuntu，几十秒），不占用 macOS runner 额度
- 对仓库可见性：`ops/` 是仓库内的公开文件（fork 本身是 public），记录中已排除密钥信息

## 验证方式

- [x] `bash ops/scripts/check-records.sh` 本地通过（3 条记录全部 OK）
- [x] `bash ops/scripts/new-record.sh` 试运行，能生成骨架且重名时报错
- [x] push 后 `records-check` workflow 通过（见 Actions → Records Check）
- [x] 未验证：PR 场景的 warning 分支（本仓库目前直接推 master，暂无 PR 可测）

## 风险与回滚

- 风险：记录缺小节或忘记登记索引会让 `Records Check` 变红；判断标准写死在 `check-records.sh`，改制度要同步改脚本
- 风险：记录里误写密钥/token —— 已在 `ops/README.md` 明令禁止，评审时注意
- 回滚：删除 `ops/`、`.github/workflows/records-check.yml`，并移除 `AGENTS.md` 中对应段落即可，对 App 无影响

## 关联

- 制度正文：[`ops/README.md`](../../README.md)
- 交接：[`handover.md`](handover.md)
- 被回填的记录：[ipa-ci](../2026-12-11-ipa-ci/change.md)、[rename-opfbark](../2026-12-11-rename-opfbark/change.md)
