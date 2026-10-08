# item：使用者網路分享上可能殘留 victim.zip，且 archive-move 真正目的地未定

**優先權**：低

## 現象

本 session 修 `archive-move` 設定缺欄位（synology-agent-script v1.3.7，見 `project/synology-agent-script-maintain/archive/done-archive-move-dest-share-config-null-20261007/item.md`）時，用真實設定檔重現，因檢查被誤引號，實際把 `victim.zip` 上傳到使用者分享 `\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\victim.zip`（預設 archiveShareRoot）。之後該分享無法連線，無法確認也無法刪除。另外 archiveShareRoot 預設值是否為使用者想要的長期目的地，未經確認。

## 為什麼 agent 不能直接處理

分享當下不可達，無法驗證與刪除；刪除使用者分享上的檔案屬對外動作，且目的地的選擇是使用者的決定。

## 建議下一步

分享可連線時：確認 `...\ClaudeTmp\victim.zip` 是否存在，是測試殘留（內容為測試假資料）就刪除。順便決定 `archiveShareRoot` 長期目的地，必要時改 `%APPDATA%\synology-agent-script\config.json`；後續 close-session-check 的 archive-move 就用該值。

## 2026-10-08 核對補充

分享已可連線，`ClaudeTmp` 內只有 4 個 zip（_archive-20261002-item7-stale-tmp、claude-skills-cleanup-20260911、tmp、wiki-inbox），**`victim.zip` 已不存在**，殘留部分已解決。僅剩「archiveShareRoot 長期目的地是否維持現值」待使用者裁示。
