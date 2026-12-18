# 窄版 Google Play 分頁蓋住 account1，BackTitle 關不掉（2026-12-09）

## 事實
- 12-09 00:08–00:18（單跑對照實驗中）account1 被「Google Play ✕」分頁蓋住，內容是「需要驗證。請登入你的 Google 帳戶。／再試一次」。MuMu 視窗放大位移到約 x242–1160、y227–790。
- `BackTitle` 跑滿 600 秒沒回首頁；分頁樣板在這張圖上最高分：`1794220000001.png` 0.78、`1794220000002.png` 0.76（門檻 0.85）。
- `ExitAPP` 在放大的視窗上對不到 ✕，直接 `finish`；實驗腳本照樣放鎖，視窗留在遠端桌面到 00:32（我的錯：臨時 main 沒照 OPERATION-DETAILS §2 先關殘留分頁）。

## 處理（12-09 00:32）
- 新樣板 `1794360000001.png`（114x27，取自 00:19:55 截圖）＋ `CloseAdTabNew()`（similar 0.85、targetOffset(45,0)），接在 `BackTitle` 分頁迴圈後面。只按分頁 ✕，不碰登入。
- 既有 580 張截圖比對：≥0.70 的只有 9 張，全部是這個分頁（1.000）。
- live 確認：00:32:02 `BackTitle close GooglePlay tab (narrow)` → 視窗回到正常位置 (443,26,516,965) → `ExitAPP closeMUMU` → 截圖遠端桌面乾淨。接進正式檔的內容與實跑副本逐字相同。
- 快照：`D:\GameKnownGood\PokeCard\2026-12-09_0030`。
- 證據：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-08\tapexp\`（`screenshots\001400_BTbackpre.png`、`001955_TapExpExit.png`、`003227_ResidueMid.png`、`003236_ResiduePost.png`）。

## 後續（review 負責看）
- 排程輪再出現 `close GooglePlay tab (narrow)` 就累計晉升天數。
- 看 account1 的「需要驗證 Google 帳戶」分頁會不會一再彈出；一再彈出代表遠端機 MuMu 的 Google 帳戶要重新登入（登入只能使用者自己做）。
