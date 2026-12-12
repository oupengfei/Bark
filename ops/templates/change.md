# 变更文档（change）

> 复制本文件到 `ops/records/YYYY-MM-DD-<slug>/change.md` 后填写。六个小节缺一不可，
> `ops/scripts/check-records.sh` 会检查；删掉小标题或留空视为未完成。

# 变更：<一句话标题>

- 日期：YYYY-MM-DD
- 类型：功能 / 修复 / 构建 / 故障 / 文档 / 重构
- 作者：<谁做的>
- 关联：commit `<sha>`、release `<tag>`、workflow run `<id>`

## 背景与目标

这次为什么动它。之前是什么状态、问题现象是什么、要做到什么程度算完成。
故障类记录还要写：发现时间、影响面、时间线（发现 → 定位 → 处置 → 恢复）。

## 改动内容

按模块/文件列出，说清「改了什么」和「为什么这么改」。

- `path/to/file`：改了什么，为什么
- `.github/workflows/xxx.yml`：改了什么，为什么

## 影响范围

- 受影响的 target / 页面 / 接口 / 构建产物
- 是否影响签名、Bundle ID、推送能力、App Group、数据库 schema
- 对用户可见的变化

## 验证方式

怎么确认这次改动有效，写可复现的步骤或核对项：

- [ ] 命令 / CI run 编号 + 结论
- [ ] 产物核对项（解包、Info.plist、二进制字符串等）
- [ ] 未验证的项要显式写「未验证，原因」

## 风险与回滚

- 风险点：…
- 回滚步骤：revert 哪个 commit / 重跑哪个 workflow / 删除哪个 release / 恢复哪个配置

## 关联

- 相关记录：`ops/records/.../handover.md`
- 相关 issue / PR / 上游讨论：…
