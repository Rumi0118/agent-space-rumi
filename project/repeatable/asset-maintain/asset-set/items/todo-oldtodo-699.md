# 舊 TODO.md 第 699 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 699–704 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] asset.ps1 的 asset 存放路徑解析早已失效** <sonnet>
  Notes:
  2026-08-27 順手發現（既有問題，非 memory 退場造成）：asset.ps1 的 Get-MemoryDir / Read-MemoryForSlug / Resolve-StoragePath 靠讀 reference_asset_storage_path_*.md 來解析 chatgpt-ask / gemini-ask / geminiweb-ask 的後端 script 路徑，但這類檔案在 memory 資料夾 100 份裡一份都沒有，機器上其他地方也搜不到。
  現象：asset.ps1 -Action describe 回傳的 domain_defaults 是空的 {}（Get-DomainDefaults 用 try/catch 吞掉錯誤，所以不會報錯，只會在沒帶 -Slug 時丟「No default slug for domain」）。
  要做的事：確認這三個 ask 動作現在是否真的還能不帶 -Slug 使用；若不能，決定是把路徑解析改成 knowledge asset、直接寫死，還是移除這段死碼。
