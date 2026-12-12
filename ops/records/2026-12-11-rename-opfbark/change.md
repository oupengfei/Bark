# 变更：App 改名 opfbark，移除设置页捐赠列表与「恢复订阅」

- 日期：2026-12-11
- 类型：功能
- 关联：commit `7efc866`、`3cf7504`；run `48862088174`；release `v1.0.0-build.1.11`

## 背景与目标

这是个人自签使用的 fork，不打算走 App Store，因此：

1. App 名字要改成 **opfbark**，与上游 Bark 区分
2. 设置页最下方的「捐赠」内购列表用不上（没有配置 App Store Connect 内购），点进去只会报错
3. 页脚最后的「恢复订阅」同理，属于无意义入口

目标：界面上不再出现捐赠/订阅入口，App 名称在 iPhone、iPad、Watch、Widget 上统一为 opfbark。

## 改动内容

**改名**

- `Bark/Info.plist`：`CFBundleDisplayName` → `opfbark`（主屏显示名）
- `Bark.xcodeproj/project.pbxproj`：watch target 的 `INFOPLIST_KEY_CFBundleDisplayName` → `opfbark`（两处，Debug/Release）
- `BarkWatch/Info.plist`：补 `CFBundleDisplayName = opfbark`（与上一条双保险）
- `Controller/SectionViewController-iPad.swift`：`self.title = "Bark"` → `"opfbark"`
- `Widget/Widget.swift`：Widget 标题兜底 `message.group ?? "Bark"` → `"opfbark"`（两处）
- 未改：`CFBundleName`、`PRODUCT_NAME`、Bundle ID `me.fin.bark`、URL scheme `bark`

**去掉捐赠**

- `Controller/MessageSettingsViewModel.swift`：删除整个「捐赠」section（`bark.oneTimeDonation.18`、`bark.continuousSupport.18`），删除 `MessageSettingItem.donate` 枚举
- `Controller/MessageSettingsViewController.swift`：删除 `DonateCell` 注册、`modelSelected` 里的购买处理、`case .donate` 分支，以及随之无用的 `import SVProgressHUD` / `import SwiftyStoreKit`
- 删除 `View/DonateCell.swift`，并同步删除 `project.pbxproj` 中 4 处引用（`PBXBuildFile`、`PBXFileReference`、group children、`Sources` build phase）

**去掉恢复订阅**

- `View/MessageSettingFooter.swift`：页脚只保留「版本号 + 隐私政策 · 用户协议」
- `Controller/MessageSettingsViewController.swift`：删除 `openLink` 里的 `restoreSubscription` 分支与 `SwiftyStoreKit.restorePurchases`

## 影响范围

- 用户可见：设置页少一个 section、页脚少一个链接；App 名称变化
- 未影响：Bundle ID、推送（APNs）、App Group `group.bark`、数据库 schema、深链 `bark://`
- `SwiftyStoreKit` 依赖仍保留（`Bark/AppDelegate.swift` 里还有 `completeTransactions`），只是不再有 UI 入口
- Watch 端：`me.fin.bark.watch` 的显示名同步变为 opfbark

## 验证方式

- [x] run `48862088174` 全绿
- [x] 下载 `v1.0.0-build.1.11` 的 IPA 解包核对：
  - iPhone `Payload/Bark.app/Info.plist` → `CFBundleDisplayName = opfbark`，`CFBundleIdentifier = me.fin.bark`
  - Watch `Payload/Bark.app/Watch/BarkWatch.app/Info.plist` → `CFBundleDisplayName = opfbark`
  - 主二进制内 `bark.oneTimeDonation.18` / `bark.continuousSupport.18` 出现 **0 次**
  - 主二进制内 `restoreSubscription` 字面量出现 **0 次**（`restorePurchases` 仍在，属于 SwiftyStoreKit 库符号）
- [x] 构建出的 IPA 结构与上一版一致（arm64、3 个扩展 + Watch App、未签名）

## 风险与回滚

- 风险：`CFBundleDisplayName` 只影响显示名，`CFBundleName` 仍是 Bark；某些工具（如部分文件管理器）可能仍显示 Bark，属预期
- 风险：Watch 名称同时受 Info.plist 与 `INFOPLIST_KEY_*` 影响，只改一处不生效（本次已踩，见 handover）
- 回滚：`git revert 7efc866 3cf7504`，然后重跑 Build IPA；旧版本 IPA 仍在 Release 里

## 关联

- 变更过程与坑位：[`handover.md`](handover.md)
- 构建流水线：[`ops/records/2026-12-11-ipa-ci/change.md`](../2026-12-11-ipa-ci/change.md)
