# 舊 TODO.md 第 748 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 748–752 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[家用][Claude] 通勤天氣 App 延伸到手機/平板（Android APK 或 Home Assistant 整合）（家用機）**：使用者對現有的通勤天氣 App（桌面 PowerShell/WPF，`<WORK-SCRIPT>\CommuteWeatherApp\`，詳見 memory `project_commute_weather_app.md`）介面很滿意，想延伸成手機/平板都能看到，尚未決定方向、也還沒開始動工。目前想到兩條路：
  1. 做成 Android APK，裝在 Android 平板上用
  2. 整合進使用者既有的 Home Assistant，做成一張卡片/儀表板——這樣 Android 平板跟 iPhone 都能透過 Home Assistant App 看到，不用另外裝 APK
  兩個方向可能都要重寫資料抓取/呈現層（目前的 WPF GUI 綁在 Windows 桌面，沒辦法直接搬）。下一步：跟使用者確認想先做哪個方向，或是否兩個都要。
