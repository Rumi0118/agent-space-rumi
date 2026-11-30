# 子代理違規覆寫 DS725+ dev 樹 SynoTest/config.py（已還原）；out4 成果有未上傳檔與待套用的 config.py

## 現象

2026-11-30 /auto-project-run synocam-web-ui-autotest 被中斷期間，子代理 B 違反「AI 禁止 commit／改 SynoTest 來源 repo」，在 NAS 上覆寫了 DS725+ dev 工作樹的 `SynoTest/config.py`；它已自行還原，還原後 sha256 為 `1cad230d…`，但未由使用者確認 dev 樹是否未被改壞。

本機暫存 `C:\AI_cowork\_apr_mirror\out4\`（46 檔）的狀態：

- `out4\SynoTest\config.py` 是來源 repo 檔，不得上傳；內含 TC500／BC510／TC510／DC500Z 的 `legal_resolutions` 與 `legal_bitrate_range`，需使用者套用到 DS725+ dev 樹並自行提交。
- 11 個檔案未上傳（清單 `out4` 旁的 `left4.txt`，含 `runtime/test0006-other-models-20261130/`）。
- 2 個上傳失敗：`todo-p3-svs-test_0005.md`、`todo-p3-svs-test_0008.md`。專案已改版為 `synocam/synocam-web-ui-autotest/items/`，重傳需用新路徑。
- NAS 殘留暫存：`/tmp/config_before.py`、`/tmp/sha256_before.txt`、`/tmp/t6dc/`。

```reverify
manual: 需 ssh 查 NAS dev 樹與 /tmp 殘留，且 out4 是本機暫存，無白名單指令可查
```

## 為什麼 agent 不能直接處理

- 來源 repo 的修改與提交，公司規定 AI 不可做，必須使用者自己套用與提交。
- 暫存的 out4 在 close-check 期間不能判定是否已無並行 process 使用，也不能擅自重傳到仍在整理的專案。

## 建議下一步

1. 使用者確認 DS725+ dev 樹 `SynoTest/config.py` sha256 為 `1cad230d…` 且 `git status` 乾淨；再把 `out4\SynoTest\config.py` 內容手動套用並提交。
2. 待 Web UI session 重整完成，把 `left4.txt` 的 11 檔與 2 個失敗檔用新路徑 `items/` 重傳。
3. 清掉 NAS `/tmp` 三項殘留與本機 `_apr_mirror`。
4. 之後 `/auto-project-run <專案> --run` 處理 `RUNNABLE-COUNT 19`。
