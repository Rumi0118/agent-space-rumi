# RESUME — 最權威進度／下一步

> **這份是進度的唯一權威**。與其他檔案衝突時以本頁為準。
> 每個 session 結束前必須更新。

**最後更新**：2026-09-26 ｜ 文青/OldStyle/Acoustic 分類完成（續跑後 O1–O3 GREEN）；目前無待辦

---

## 現在的狀態

- 存取：**Spotify Web API（PKCE，無 Client Secret）**，Client ID 在 `work-script/spotify/config.json`；token 含寫入 scope（`playlist-modify-public/private`）
- 腳本 `work-script/spotify/spotify.js`（Node，無依賴）：
  - 唯讀：`auth [--write]` / `export` / `dupes`
  - 合併：`merge-plan` / `merge-apply` / `verify-merge`
  - 搬移：`move-plan` / `move-apply` / `verify-move`
  - 去重複：`dedupe-plan` / `dedupe-apply` / `verify-dedupe`；API 行為探測 `probe-remove`
  - 其他：`rename` / `unfollow`
- `.token.json` 與 `backup/` 在 `.gitignore`（個人資料與憑證不進 git）
- 使用者的「整理」定義：**A 類去重複、合併、改名**；B 類（同名不同版本）、C 類（跨歌單重複）明確不處理
- 歌單現況：29 個（自有 13、他人 16）

### 已完成（2026-09-25～26，皆 O1–O3 GREEN）

| plan | 內容 |
|---|---|
| `spotify-merge-mandarin` | 1sing 改名 Mandarin，併入 1Listen 的 162 首（597→759），刪 1Listen |
| `spotify-merge-metal-eng` | Metal 的 19 首接到 Eng（344→363），Metal 保留 |
| `spotify-move-flesh-juicer` | Flesh Juicer 3 首從 Eng 移除（→360），Mandarin 補 1 首（→760） |
| `spotify-merge-anime-jpn` | 動漫歌曲 的 190 首接到 Jpn（296→486），刪 動漫歌曲 |
| `spotify-dedupe-a` | A 類 11 組去重複（Mandarin 759、TWN 183、Eng 351），刪 4 個空歌單（36→32） |
| `spotify-distribute-wenqing-oldstyle-acoustic` | 文青/OldStyle/Acoustic 70 首依語言分類（Mandarin 788、TWN 184、Eng 361、Jpn 488），刪 3 來源（32→29）；09-25 限流中斷、09-26 續跑完成 |

### 已知 API 限制

- `DELETE /playlists/{id}/items` 忽略 positions，同 uri 全刪 → 去重複只能「全刪再補回」，補回項 added_at 變當天（使用者已接受）
- 別人的歌單讀不到內容；audio-features 不可用（無法依曲風/心情自動分類）

### 備份

- `backup/2026-09-25T06-12-54/` —— **任何寫入前的原始基準**（38 歌單）
- `backup/2026-09-25T06-58-18/` —— 第一輪整理完成後（32 歌單）
- `backup/2026-09-26T10-14-52/` —— 分類完成後現況（29 歌單）
- 中間各步驟的 export 也在 `backup/`；被刪歌單的完整曲目在各 plan 的 `evidence/merge-plan.json`

## 下一步

目前沒有待辦。日後再整理：先 `export` + `dupes` 看現況；每次寫入照既有模式開 `plans/`（Contract 先 commit → plan → 負向測試 verify → apply → export → verify）。**注意限流**：少做全量 export。

## 未提交的變更

無（本 session 的 commit 皆在本機，未 push）。
