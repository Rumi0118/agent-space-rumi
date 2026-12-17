# RESUME — 最權威進度／下一步

> 一次性專案，**已結案**。本頁記錄結案狀態，不是進行中的進度。

**最後更新**：2026-08-29 ｜ session `claudecode-7b` 建立（轉資料夾骨架時初始化）

---

## 結案狀態

**已診斷，使用者決定不修。系統維持原狀未變更。**

家用機（`C:\ClaudeCode` 所在機器）的 Claude Desktop **Cowork 功能不可用**，
畫面顯示「Missing HCS services: HNS, vmcompute」。

## 根因（2026-07-18 診斷確認）

缺少 `vmcompute` / `hns` 兩個 Windows 服務，因為 Windows 選用功能
**「Virtual Machine Platform」沒有啟用**。

硬體／韌體端沒問題——CPU 虛擬化擴充、韌體虛擬化開關、SLAT、DEP **四項皆通過**。
純粹是 Optional Feature 沒開。

## 為什麼不修

啟用 Virtual Machine Platform（或進一步的 Hyper-V）需要重開機才生效，
而這台機器同時裝了 **Nox（夜神 Android 模擬器）**。Hyper-V／虛擬化層容易與 Nox 的
虛擬化方式衝突，導致 Nox 開不起來或不穩。

使用者評估後選擇**保留 Nox 正常運作，放棄修 Cowork**，原話：「會影響到 Nox 那就不要動了」。

## 沒有下一步

**這是決策結案，不是待辦。** 現況：`vmcompute` / `hns` 服務仍不存在，
`HypervisorPresent` 仍為 False，Cowork 在這台機器上維持不可用。
Claude Code（CLI）不受影響，正常使用。

> 重新開啟這個議題的唯一條件：使用者不再需要 Nox。**不要主動建議修復。**

## 未提交的變更

無。本資料夾已於 2026-08-30 commit 並 push 至 GitHub + NAS（基準 commit `ef5e6c6`）。
