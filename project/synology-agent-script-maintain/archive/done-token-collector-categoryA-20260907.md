---
source: STATE.md
source_heading: "2026-09-07 — `07-plans/TODO.md` [長期任務] TOKEN 節省 collector Category A 子項核對（全數已由上方 8 項遷入涵蓋，無新增）"
original_date: 2026-09-07
status: done
---

## 2026-09-07 — `07-plans/TODO.md` [長期任務] TOKEN 節省 collector Category A 子項核對（全數已由上方 8 項遷入涵蓋，無新增）

使用者對 TOKEN 節省 collector 做子項分類時，指定其中「synology-git-backend / script-steward 缺 verb、工具層問題」一類（Category A）歸類到本檔案。逐項核對後確認：

- 「頂層 08-archive/*.tar.gz 封存無 verb，全程手工」（2026-08-25 案例14觀察A）——已由上方 2026-09-07 8 項遷入第 4 項（09-archive 封存 script）涵蓋。
- 「remove action 路徑防護 regex 寫錯（\. 應為 \.\.）」——已由上方 2026-09-07 8 項遷入第 3 項 (c) 涵蓋。
- 「publish 的 -Paths 只 scope git add 不 scope git commit」——已由上方 2026-09-07 8 項遷入第 3 項 (d) 涵蓋。
- 「直接呼叫 synology-git-backend.ps1 手動組 identity 參數，繞過 script-steward wrapper」（2026-08-25 案例14觀察B）——已隨 script-steward.ps1 於 2026-09-06 確認刪除而失去對象，判定 moot，不追加待辦。

**結論**：Category A 全部子項已被本檔案既有記錄涵蓋，無新增待辦；本節僅作為 TODO.md 全文封存過程的核對留痕。

---

