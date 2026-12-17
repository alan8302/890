# PROJECT: FRONTIER

Godot 4 行動合作塔防射擊遊戲原型。

## 目前功能
- 最高 4 人 ENet 區域網路多人遊戲
- 戰鬥中加入房間
- 六位英雄、槍械數值、被動與主動技能
- 虛擬搖桿、射擊、技能、自瞄與鍵盤操作
- 敵人波次與醫療、護盾、增益效果

## 英雄選擇
遊戲開始後可從畫面下方選擇英雄；選擇結果會套用到目前玩家角色。

## Android 匯出
1. Godot Editor：Project → Export → Add → Android。
2. 安裝 Android Export Template。
3. 設定 JDK、Android SDK、Debug Keystore。
4. 匯出 APK 或 AAB。

## iOS 匯出
1. 使用 macOS 與 Xcode。
2. 安裝 iOS Export Template。
3. 設定 Apple 開發者憑證與 App Identifier。
4. 匯出 Xcode 專案並由 Xcode Archive 上架。

## 執行
1. 使用 Godot 4.3+ 開啟專案。
2. 執行 `scenes/main.tscn`。
3. 主機建立房間；其他裝置輸入主機區域網路 IP 加入。
