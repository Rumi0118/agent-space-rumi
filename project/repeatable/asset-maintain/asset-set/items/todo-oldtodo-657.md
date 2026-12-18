# 舊 TODO.md 第 657 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 657–666 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] NAS git hook 規劃退場，不做備份** <sonnet>
  Notes:
  使用者 2026-08-27 表態：`<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update` 不需要備份進 git，之後會要求移除。此項先記錄方向，實際執行等使用者指示。
  現況：這支 hook 只存在 NAS 端，不在 git 裡。本 session 曾兩次修改它（補 core.quotepath=false 解決中文檔名誤判、把 project 加進 root 白名單）。
  移除後會失去的東西（決策時要知道代價）：
  - CONTRACT.md 的 I-1 強制層——規則 1（Contract 必須先於 Evidence）與規則 5（Evidence 存在後改 Contract 需 contract-amend 前綴）目前是靠這支 hook 在 push 時擋下，移除後整套 Contract 只剩文件約束、無技術強制
  - TAXONOMY 的 root 目錄檢查——本 session 它實際擋下兩次：commands 未宣告、中文檔名誤判。移除後新增未宣告的 root 目錄不會有任何阻力
  移除前要決定的事：I-1 與 TAXONOMY 的檢查要不要換個位置實作（例如本機 pre-push hook、或併進 workflow-backup-git.ps1 的 push 前檢查），還是接受降級為純文件約束。
  相關：CONTRACT.md 的 Enforcement 段、CONTRACT.rules.json、TAXONOMY.rules.json 都描述了這些規則，hook 移除後那些描述會與實況不符，要同步更正。
