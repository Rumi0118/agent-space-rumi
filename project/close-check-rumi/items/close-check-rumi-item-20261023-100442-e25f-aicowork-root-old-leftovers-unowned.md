# 2026-10-23 收尾：本機 C:\AI_cowork 根目錄累積舊 session 殘留，歸屬不明未清

## 現象
`C:\AI_cowork` 根目錄除本日 session 已清掉的暫存外，仍有 8 月至 10 月的舊殘留：`_audit_*.md/json`、`_contract_current.md`／`_contract_draft.md`（含 `.basehash`）、`RESUME_dump.md`（約 114 KB）、`.tmp_*`、`.tmp-crossdevice`、`.staging`、`__pycache__`，以及兩個檔名異常的檔案 `C:AI_coworkstaging_synocam_release_test.py`、`C:tmpmergenotes_conflict.md`（反斜線被吃掉的產物）。這些不是本 session 產生的。

```reverify
manual: local path not portable (C:\AI_cowork 只存在於這台 Windows 機器)
```

## 為什麼 agent 不能直接處理
無法確認這些檔案是否仍被其他 session、排程工作或未完成專案依賴（如 `.staging` 與 `_contract_*` 疑似屬進行中的合約審核），規則要求「無法確認零價值」時走 `archive-move`，但本輪沒有確認歸屬的依據；遞迴強制刪除指令也會被 hook 擋下。

## 建議下一步
1. 先逐一查歸屬：`_contract_*` 與 `.staging` 對照相關專案 STATE；`RESUME_dump.md`、`_audit_*` 對照 8 月底的對應 session。
2. 確認無依賴者用 `synology-agent-script` 的 `archive-move` 處理（壓縮→NAS→雜湊核對→才清空）；兩個檔名異常的檔案可先看內容再決定。
3. 不用遞迴強制刪除（被 hook 擋，也不留救回路徑）。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261023-100442-e25f-aicowork-root-old-leftovers-unowned.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-e25f | delegate/ccr-cls-e25f/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-e25f` 已上本地佇列，回收前不要自行製作。
