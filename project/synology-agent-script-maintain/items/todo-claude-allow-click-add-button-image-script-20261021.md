# claude-allow-click：新增按鈕截圖為重複的固定流程，且新版「Always allow」圖尚缺

## 現象
2026-10-21 使用者回報「allow click 又有圖不作用」，新增 `assets/allow_once_v4.png`（v1.5.0，commit `11f5193`）。這是第 5 次（v1.1.0、1.2.0、1.3.0、1.4.0、1.5.0）重複同樣的人工流程：截全螢幕 → 裁按鈕 → 存到 `assets/` → 改 `main.py` 清單 → 改 `build.ps1` `--add-data` → 寫 `CHANGELOG.md` → 用 `.venv` 重新 PyInstaller 打包 → 用 `synology-git-backend push-files` 推上去（還要先逐檔 `read -LocalFile` 登記 baseline）。其中 `.venv` 在 `~/.claude/tools/claude-allow-click-src/.venv`（舊副本）。另外新版「Always allow」按鈕樣式尚未擷取（當時畫面只有 Allow once），CHANGELOG 標為待補。
來源：使用者原文「這邊 allow click 又有圖不作用 請幫我新增圖」。

```reverify
manual: human judgement
```

## 為什麼 agent 不能直接處理（屬 Intent 2 固定動作，只記錄）
這是不需 LLM 判斷的機械流程（改清單、改 build、打包、推送），適合做成 script；但「截哪一顆按鈕、裁切範圍」需要畫面上有彈窗，且是否值得做成工具需使用者另外裁示。

## 建議下一步
- 做一支 `add-button-image` script：輸入截圖與座標 → 裁切存檔、自動補 `main.py`／`build.ps1`／`CHANGELOG.md`、打包、以 backend 推送。
- 下次畫面出現含「Always allow」的彈窗時補擷取 `always_allow_v4.png`。
