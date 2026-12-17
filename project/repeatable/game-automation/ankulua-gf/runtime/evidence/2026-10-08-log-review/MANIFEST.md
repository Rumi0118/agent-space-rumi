# 2026-10-08 log review 證據（第 5 次，窗口 10-06 10:55 → 10-08 18:58）

對應 item：[../../../items/todo-script-silent-stop-nox-home-lock-starved-1008.md](../../../items/todo-script-silent-stop-nox-home-lock-starved-1008.md)

| 檔案 | 來源／時間 | 看過？ | 說明 |
|---|---|---|---|
| `1858_nox_window_android_home.png` | 我用 `PrintWindow` 抓 Nox 視窗，10-08 18:58 | 已看 | Nox 在 Android 桌面；有 AnkuLua Pro2／少女前線圖示，無 AnkuLua 懸浮窗 |
| `1535_GFTitleGFExitGame_blank.png`、`1538_ExitGameFail_blank.png` | `0AutoLog\GirlsFrontlineGFTitleGFExitGame.png`、`…ExitGameFail.png`（15:35、15:38） | 只比 md5／大小（2,508 B，md5 相同 `ed236b6462bb`），**未開啟檢視內容** | 同一張小圖；內容我未確認是全白或全黑 |
| `2113_nox_after_manual_tap.png` | `PrintWindow` Nox，10-08 21:13 | 已看 | 使用者點過後仍在 Android 桌面，遊戲未開 |
| `0108_nox_now.png` | `PrintWindow` Nox，10-09 01:07 | 已看 | 仍在 Android 桌面，遊戲未開 |
| `Desktop_orig_20180907.png`、`Desktop_new_20261009.png` | 原樣板備份與當日自 Nox 裁的新樣板 | 已看（並排） | 新樣板試用無效，已 revert |
| `0741_`、`0756_`、`0820_GFChange3Fail.png` | `0AutoLog\GirlsFrontlineGFChange3Fail_*.png` | 只看 0741（梯隊 10 只有 Zas M21、4 格空＝預期狀態）；0756、0820 **未看** | 10-08 三次換隊失敗鏈 |
| `GirlsFrontline_Oct_08_main_snapshot-1858.txt` | GF 主 log（停寫於 15:38:32） | — | 完整 |
| `GirlsFrontline_Oct_07_main_final.txt` | GF 主 log（停寫於 23:32:57） | — | 完整 |
| `Ankulua_2026-10-08_Log_snapshot-1858.txt` | SikuliX `Ankulua.py` log（含 semaphore 等待行） | — | 看出 14:25→17:59 無法取得鎖 |
| `game-scheduler_2026-10-08_excerpt.txt` | 排程器 log 節錄（00、01、02、14、15、17、18 點） | — | `Triggered PokeCard`／`Stop-GameScripts`／paused |

未保存：PokeCard 的 `Reboot.bat` 迴圈 log（另一專案）；17:59 `Ankulua.py` 當時畫面（無截圖）。
