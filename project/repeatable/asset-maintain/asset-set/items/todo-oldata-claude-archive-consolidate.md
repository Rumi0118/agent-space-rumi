# OldData 散亂的 claude 備份整理到 Claude-archived，並防止再散亂

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「<NAS-SMB>\OldData 有很多之前的散亂 claude 做的備份，要整理到 <NAS-SMB>\OldData\Claude-archived，並且避免再次被搞亂」

做法：先唯讀盤點 <NAS-SMB>\OldData 底下 claude 相關資料夾，列清單給使用者確認，再搬到 Claude-archived（只搬不刪）。防再散亂：在 OldData 根放一份命名規則說明，並在 project 的 AGENT.md 紅線加上「備份只能寫進 Claude_backup 或 Claude-archived」。注意：game-fix 的歷史記錄原文曾提到 OldData\game-fix 與 commands-retired 兩處封存位置，搬動前要確認沒有檔案被引用。
