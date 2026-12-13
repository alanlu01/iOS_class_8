# ClockRows · 世界時鐘

[彼得潘 SwiftUI 作業 #251](https://medium.com/p/872f16ae25c5) 以 iPhone「時鐘」的世界時鐘分頁為範本，練習在同一列排版城市、日期差、時差與當地時間。

<img src="screenshots/world.png" width="320" alt="世界時鐘模擬器畫面">

用 Xcode 開啟 ClockRows.xcodeproj，選擇 ClockRows 和 iOS 17 以上的 iPhone 模擬器，按 ⌘R 執行。按 ⌘U 執行介面測試。

- 基本版使用 HStack 排列左右兩欄，VStack 堆疊多列。
- 進階版 1 將單列抽成 ClockRow，外層 ScrollView 負責垂直捲動。
- 進階版 2 由 ForEach 讀取 City 陣列，使用時區識別碼區分城市。

TimelineView 每分鐘更新時間。預設顯示 12 座城市，可按右上角「＋」搜尋並加入其他城市，或按「編輯」移除。城市清單在重新啟動後重設。底部分頁列僅供畫面仿製。
