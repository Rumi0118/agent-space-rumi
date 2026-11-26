# Synology SSL VPN Client 安裝介面切換英文系統語系後仍顯示簡體中文，尚未解決

## 現象

2026-11-26/27 在 10202-DT-005 處理 Synology SSL VPN Client 1.4.13（0704）安裝：per-user 遷移錯誤已解決（刪除孤兒 SID 的 Product 機碼後，事件記錄顯示 1.0.10704 安裝成功）。但使用者把 Windows 顯示語言清單改為 en-US 第一後，安裝介面仍為簡體中文。已確認：NAS 與 Downloads 的 MSI SHA256 相同；MSI 本體為純英文（Control／Dialog／ActionText／UIText 無非 ASCII），Template 列 20 種語言（含 1033、1028、2052），語言由安裝時的使用者顯示語言決定。解除安裝登錄的版本 1.0.10687 與事件記錄 1.0.10704 不一致，原因未明。

```reverify
manual: 需使用者登出再登入後重新執行安裝並觀察介面語言，無法機械重驗
```

## 為什麼 agent 不能直接處理

登出／登入會結束使用者的工作階段；安裝介面實際語言只有使用者開啟安裝程式才能看到。agent 無法代為登出，也不應在使用者未同意下重新安裝或解除安裝 VPN 用戶端。

## 建議下一步

使用者登出再登入（或重開機）後，在 `C:\ClaudeCode` 以 `msiexec /i "<MSI 路徑>" /L*v C:\ClaudeCode\msi.log` 執行安裝；從 log 找 `Language`／`ProductLanguage`／`UILevel` 與 `TRANSFORMS`，確認選用的語言。仍是簡中則檢查 `HKCU\Control Panel\Desktop` 的 `PreferredUILanguages` 與 `HKU\.DEFAULT`，必要時以 `ProductLanguage=1033` 強制英文。順便確認 1.0.10687 與 1.0.10704 的差異（`C:\ClaudeCode\synology-sslvpn-S-1-5-21-3685756887-1165241447-1540278090-1843.reg` 為刪除前備份，確認安裝成功後才可清掉）。
