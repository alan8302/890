# PROJECT: FRONTIER

基於 Godot 4 的 4 人合作 TD 射擊遊戲原型。

## 最新整合
- 英雄選擇介面串接至玩家角色
- 每位玩家角色上方即時血條
- Android APK 與 iOS Xcode 匯出預設
- LAN 區域網路連線與戰鬥中加入
- 虛擬搖桿、射擊、技能與自動瞄準

## 匯出前置需求
- Android：安裝 Android Export Template、JDK 與 Android SDK。
- iOS：使用 macOS、Xcode、安裝 iOS Export Template 與 Apple 開發者憑證。
- 修改 `export_presets.cfg` 中的 package name 或 bundle identifier。

## 執行
使用 Godot 4.3+ 開啟專案並執行 `scenes/main.tscn`。
