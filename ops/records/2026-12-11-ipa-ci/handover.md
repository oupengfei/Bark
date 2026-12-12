# 交接：新增 GitHub Actions 构建未签名 IPA 并自动发布 Release

- 对应变更：[`ops/records/2026-12-11-ipa-ci/change.md`](change.md)

## 当前状态

- `build-ipa.yml` 可用：Actions → **Build IPA** → Run workflow，输入 `runner`（默认 `macos-15-intel`）与 `xcode`（默认 `26.3`）
- 单次构建约 25 分钟（pod install 2 分钟 + archive 20 分钟 + 打包发布 1 分钟）
- 产物发布在本仓库 Release，未签名
- 最近一次成功：run `48834452874` → release `v1.0.0-build.1.9`
- 注意：截至 2026-12-13，`v1.0.0-build.1.9` 的 **tag 还在，但其 Release 已被删除**；当前唯一可下载的是 `v1.0.0-build.1.11`

## 关键入口

- 工作流：`.github/workflows/build-ipa.yml`
- 触发：仓库 Actions 页 → Build IPA → Run workflow；或
  `POST /repos/oupengfei/Bark/actions/workflows/build-ipa.yml/dispatches`，body `{"ref":"master","inputs":{"runner":"macos-15-intel","xcode":"26.3"}}`
- 产物：Release 资产 `Bark-<版本>-<build>-unsigned.ipa` / `.ipa.sha256` / `-dSYM.zip`
- 失败时：run 详情页底部 Artifacts → `build-log-<run>`，或
  `GET /repos/oupengfei/Bark/actions/jobs/<job_id>/logs`
- 一次性命令：

  ```bash
  xcodebuild archive -workspace Bark.xcworkspace -scheme Bark -configuration Release \
    -destination 'generic/platform=iOS' -archivePath /tmp/Bark.xcarchive \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
    DEVELOPMENT_TEAM="" ENABLE_MODULE_VERIFIER=NO BUILD_LIBRARY_FOR_DISTRIBUTION=NO
  ```

## 决策与坑

1. **fork 的 workflow 不注册**：刚接手时 `/actions/workflows` 返回 `total_count: 0`，dispatch 也 404。
   现象：文件明明在仓库里。根因：fork 的 Actions 需要一次带 workflow 文件的 push 才会注册。
   结论：往 master 推一次包含 `.github/workflows/*.yml` 的提交即可，无需手工点「Enable」。
2. **Kingfisher 模块接口校验失败**：`error: underlying Objective-C module 'Kingfisher' not found`（`SwiftVerifyEmittedModuleInterface`）。
   根因：Xcode 15+ 默认 `ENABLE_MODULE_VERIFIER=YES`，而 Podfile 用了 `use_modular_headers!` + `@_exported import Kingfisher`。
   结论：构建时传 `ENABLE_MODULE_VERIFIER=NO`（已写死在 workflow）。
3. **Realm 20 需要 Swift 6.2**：Xcode 16.4 报 `RealmSwift/…/RealmCollection.swift: cannot find type 'SendableMetatype'`。
   结论：必须 Xcode 26+；`Podfile.lock` 里是 `Realm 20.0.6`，不要随手降级。
4. **macOS runner 容量**：arm64 池排队 15 分钟后直接 `cancelled`，job 没有任何 step。
   实测：`macos-15-intel`（Intel 镜像，自带 Xcode 26.3）拿机器最快，故设为默认。
   判断方法：job 的 `runner_name` 为空且 `steps` 为 0 → 不是构建失败，是没抢到机器，重跑即可。
   连带影响：`tests.yaml` 用的是 `runs-on: macos-latest`（arm64），每次 push 基本都会这样被取消，**看起来像测试挂了，其实一个测试都没跑**（注解：*capacity constraints … macOS arm64*）。想要绿色勾就把 `tests.yaml` 也换成 `macos-15-intel` 或 `ubuntu`（单测需要模拟器，暂不可行）。
5. **`concurrency` 会互相阻塞**：曾加 `concurrency: build-ipa-${{ github.ref }}`，前一个 run 取消失败（502）导致新 run 长期 `pending`。
   结论：已移除；重试时一次只 dispatch 一条，先确认上一条已结束。
6. **`GITHUB_TOKEN` 权限**：发布 Release 需要 job 级 `permissions: contents: write`，缺了会 403。

## 待办与遗留

- [ ] 可选：给 `tag` 输入加校验（防止非法 tag），并支持「复用已有 tag 追加资产」
- [ ] 可选：dSYM zip 约 55MB，考虑拆分为按需上传
- [ ] 可选：把 `runner`/`xcode` 的组合固化成一个矩阵，容量不足时自动切换
- [ ] 观察：arm64 runner 容量恢复后，可以去掉 `macos-15-intel` 的默认值（Intel 镜像迟早会退役）
- [ ] 可选：把 `tests.yaml` 的 runner 换成 `macos-15-intel`，消掉每次 push 的红色 ✗（当前失败原因是没抢到机器，不是测试失败）

## 接手先看什么

1. 先读 [`change.md`](change.md) 的「改动内容」和「风险与回滚」
2. 按「关键入口」触发一次 workflow，确认能拿到机器（看 `runner_name` 是否非空）
3. 再看「决策与坑」第 4、5 条，避免重复踩容量和并发的坑
