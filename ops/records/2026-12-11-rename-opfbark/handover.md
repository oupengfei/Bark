# 交接：App 改名 opfbark，移除设置页捐赠列表与「恢复订阅」

- 对应变更：[`ops/records/2026-12-11-rename-opfbark/change.md`](change.md)

## 当前状态

- 最新产物：release `v1.0.0-build.1.11`（`opfbark 1.0.0 (1) unsigned IPA`），iPhone/Watch 显示名均为 `opfbark`
- 设置页结构：历史消息 / 信息 / 其他，**无捐赠 section**；页脚只有「版本号 + 隐私政策 · 用户协议」
- 已删除的中间产物：`v1.0.0-build.1.10`（Watch 名还是 Bark），其 Release 与 tag 都已删除
- 历史：`v1.0.0-build.1.9` 的 tag 仍在，但 Release 已被删除（2026-12-13 观察）

## 关键入口

- 显示名：`Bark/Info.plist`（主 App）、`Bark.xcodeproj/project.pbxproj` 的 `INFOPLIST_KEY_CFBundleDisplayName`（Watch）
- 设置页数据：`Controller/MessageSettingsViewModel.swift` → `transform(input:)` 里的 `settings` 数组
- 设置页渲染/交互：`Controller/MessageSettingsViewController.swift`（`dataSource` 闭包 + `openLink`）
- 页脚：`View/MessageSettingFooter.swift`
- 重新出包：Actions → Build IPA（`runner=macos-15-intel`、`xcode=26.3`）

## 决策与坑

1. **只改 `BarkWatch/Info.plist` 不生效**：watch target 开了 `GENERATE_INFOPLIST_FILE = YES` 且设置 `INFOPLIST_KEY_CFBundleDisplayName = Bark`，build setting 覆盖 plist。
   现象：第一次构建（release 1.10）Watch 名仍是 Bark。结论：必须改 pbxproj 里的 build setting；Info.plist 里那份是双保险。
2. **删 `DonateCell.swift` 必须同时删 pbxproj 4 处引用**：`PBXBuildFile`、`PBXFileReference`、group 的 `children`、以及 `Sources` build phase。
   只删文件不删引用 → `Build input file cannot be found`。本次用按文件名过滤整行删除的方式处理，构建通过。
3. **不要顺手删 SwiftyStoreKit**：`Bark/AppDelegate.swift` 仍在调 `SwiftyStoreKit.completeTransactions`；若彻底移除内购，要连它和 Podfile 一起删并重新 `pod install`。
4. **`CFBundleDisplayName` ≠ `CFBundleName`**：`CFBundleName` 仍为 `Bark`（`$(PRODUCT_NAME)`），`.app` 仍是 `Bark.app`。workflow 里 `Payload/Bark.app` 路径因此不需要改。
5. **验证「删干净」的方法**：不要只看界面。用 `strings Payload/Bark.app/Bark | grep -c "bark.oneTimeDonation.18"` 这类方式核对二进制里是否还有 IAP product id / `restoreSubscription` 字面量。

## 待办与遗留

- [ ] 如果连 `CFBundleName` / `PRODUCT_NAME` 也要改成 opfbark，需要同步改 workflow 里的 `Payload/Bark.app` 路径与 `Bark.app` 相关断言（当前刻意没改）
- [ ] Widget 在组件库里的显示名仍是 `Widget`（`INFOPLIST_KEY_CFBundleDisplayName = Widget`），需要的话一并改成 opfbark
- [ ] 设置页若以后要恢复捐赠，需要重新配置 App Store Connect 内购并加回 product id + 购买处理

## 接手先看什么

1. 先确认要改的是「显示名」还是「包名」——前者改 `CFBundleDisplayName`，后者要动 `PRODUCT_NAME`
2. 改名后优先看 Watch：它是唯一需要改 pbxproj build setting 的地方
3. 改完必须重跑 Build IPA 并用 `strings` 核对二进制，不能只看源码 diff
