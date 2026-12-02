# D052 優先區 session 的 NAS /tmp 暫存檔與本機 .trash\20261202 待清理

## 現象

2026-12-02 `/close-check-rumi`（機器 10206-DT-016）收尾 synocam-web-ui-autotest D052 優先區工作（agent-workspace `c1bf3cccb`、wiki-save `70b94ce88`）後，留下兩處暫存：

- NAS `rumi725p` 的 `/tmp`：`msg1201b.txt`、`chk1201g.py`、`snap1202.py`、session 筆記原稿、`todo-dc400-svs-wizard-412-20261201.md.dropped`、G4／G7 的 `*.dropped` 檔與 edit 腳本。內容都已發布進 agent-workspace / agent-space-rumi 上游，零保留價值。
- 本機 `C:\ClaudeCode\tmp\.trash\20261202\`：`apr-swua`（已發布的 tmp clone）、`session-20261202-000000-synocam-d052-priority-zones.md`（已發布 wiki 筆記原稿）、`snap1202.py`。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261202
still-true-if: exit0
manual: NAS /tmp files and local path not portable; check on 10206-DT-016 and NAS by hand
```

## 為什麼 agent 不能直接處理

- NAS 端：使用者硬規則「NAS 指令中絕不放任何刪除指令（rm 等）」（曾誤刪 Jenkins 主機 /dev/null），agent 不能在 NAS 下刪除。
- 本機端：刪除被 permission-lifecycle hook 擋下，依收尾要求第 4 條移入 `.trash`；`archive-move` 因 config `archiveShareRoot` 為空無法使用（見 [[close-check-rumi-item-20261103-002001-5a4b-archive-move-archivesharerooot-empty-rc20261030-in-trash]]）。

## 建議下一步

- 使用者於 NAS 手動 `rm` 上列 `/tmp` 檔案（全部已在上游，無須備份）。
- 使用者於 10206-DT-016 手動刪除 `C:\ClaudeCode\tmp\.trash\20261202`。
