# 变更：新增 GitHub Actions 构建未签名 IPA 并自动发布 Release

- 日期：2026-12-11
- 类型：构建
- 关联：commit `3584f08`、`c5826cd`、`0c05013`、`c26eac1`、`5bb517a`、`6560d05`；run `48834452874`；release `v1.0.0-build.1.9`

## 背景与目标

仓库原有的 CI 只有：

- `.github/workflows/tests.yaml`：跑单测
- `.github/workflows/testflight.yaml`：依赖自托管 runner `xcode-27` + Apple 证书 + `match` 仓库，直接上架 TestFlight

两条都不能产出「可以下载、自己签名的 IPA」。目标：在 GitHub 托管 macOS runner 上把手头的 fork 编成未签名 IPA，并自动发到本仓库的 Release，方便随时下载重签安装。

## 改动内容

- 新增 `.github/workflows/build-ipa.yml`
  - 触发：`workflow_dispatch`，输入 `tag`（Release 标签，空则 `v<版本>-build.<build>.<run>`）、`draft`、`runner`、`xcode`
  - 步骤：`pod install` → `xcodebuild archive`（`-workspace Bark.xcworkspace -scheme Bark -destination 'generic/platform=iOS'`）
  - 关键构建设置：`CODE_SIGNING_ALLOWED=NO`、`CODE_SIGN_IDENTITY=""`、`DEVELOPMENT_TEAM=""`、`ENABLE_MODULE_VERIFIER=NO`、`BUILD_LIBRARY_FOR_DISTRIBUTION=NO`
  - 打包：把 `Bark.app` 放进 `Payload/`，用 `ditto -c -k --sequesterRsrc --keepParent` 出 IPA；同时生成 `.sha256` 与 dSYM zip
  - 发布：`gh release create`（`GITHUB_TOKEN`，job 级 `permissions: contents: write`）
  - 把 `Bark/Bark.entitlements` 一并放进 app 包，方便重签时复用权限
- 过程中对工作流本身的迭代（同一目的，多次修正）：
  - `c5826cd` 先锁 `macos-15-intel` + Xcode 16.4（arm64 池排队拿不到机器）
  - `0c05013` 关掉 module verifier
  - `c26eac1` 把 runner 变成可覆盖输入
  - `5bb517a` 改用 Xcode 26（Realm 20 需要 Swift 6.2）
  - `6560d05` 移除 `concurrency` 分组（它让新 run 卡在 pending）

## 影响范围

- 只影响 CI 与 Release，**App 源码未改**
- 产物**未签名**：不能直接安装，需要 Sideloadly / AltStore / TrollStore 等重签
- Bundle ID 保持 `me.fin.bark`，推送能力、App Group 不受影响
- 未改动 `testflight.yaml` / `tests.yaml`（排障期间曾临时 disable `Tests`，结束后已恢复）

## 验证方式

- [x] run `48834452874` 全绿（Set up → pod install → archive → package → release 全部 success）
- [x] 下载 IPA 解包核对：
  - `Payload/Bark.app` 为 `Mach-O 64-bit arm64`（未签名，无 `_CodeSignature`）
  - `CFBundleIdentifier = me.fin.bark`、版本 `1.0.0 (1)`、`MinimumOSVersion = 15.0`
  - 含 `NotificationServiceExtension`、`NotificationContentExtension`、`WidgetExtension`、`Watch/BarkWatch.app`
  - 附件 `.sha256` 与本地 `shasum -a 256` 一致
- [x] Release 页面出现 3 个资产：`.ipa`、`.ipa.sha256`、`-dSYM.zip`

## 风险与回滚

- 风险一：**runner 容量**。arm64 macOS runner（`macos-latest` / `macos-15` / `macos-26`）多次排队 15 分钟后被取消，注解为 *“The job was not acquired by Runner of type hosted … macOS arm64 capacity constraints”*。当前默认使用 `macos-15-intel`。
- 风险二：**Xcode/依赖耦合**。Xcode 16.4 编不过 Realm 20（`cannot find type 'SendableMetatype'`），必须 Xcode 26+；镜像升级后要重新验证。
- 风险三：产物未签名，误发给用户会被当成「装不上」。
- 回滚：删除 `.github/workflows/build-ipa.yml` 与相关 Release 即可，对 App 无副作用。

## 关联

- 排障细节与「坑位」见 [`handover.md`](handover.md)
- 后续改名与去捐赠改动：`ops/records/2026-12-11-rename-opfbark/change.md`
