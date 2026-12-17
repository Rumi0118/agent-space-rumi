# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 讀 `PROJECT.md` —— 腳本規格與已知坑。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
使用者當下回報的腳本執行結果          ← 最高
  > agent/PROJECT.md（規格）
  > runtime/PROCESS_LOG.md（歷史決定）
```

## 2. 紅線

- **腳本檔案在 `C:\ClaudeCode\work-script\free-games\`**，不在本 project/ 目錄。動腳本前先確認路徑。
- **每次動腳本後必須實際執行一次**驗證不崩潰——不能只看 code review 就說完成。
- **PS1 檔在 Big5 系統需加 UTF-8 BOM**（0xEF 0xBB 0xBF）。用 Write tool 存完後，必須補 BOM；HTML 輸出不加 BOM（`WriteAllText` 用 `UTF-8`，不是 `UTF-8-BOM`）。
- **git 不准 `add -A` / `add .`** —— 本 repo 永遠有其他 session 進行中修改，一律只 `git add` 當次真正改到的檔案。
- **不要改動 `TAXONOMY.md` 或 `TAXONOMY.rules.json` 以外的 root 層規範檔**。

## 3. 常見踩雷（務必讀 PROJECT.md 確認細節）

- Bahamut article regex 結尾邊界：`(?s)class="c-article__content"[^>]*>(.*?)</div>\s*<(?!div)` — 不能用 `class="c-article__tag`（不緊接在 `</div>` 後）。
- HTML template 裡不能用十六進位 HTML entity（`&#514d;` 是十進位 514 + 字母 d，不是免）——一律直接寫 Unicode 字元。
- 4gamers category URL 回 308 無限跳轉，改用 `/rss` endpoint + 關鍵字過濾。
- `Invoke-WebRequest` headers 不能帶 `Connection` key（`Keep-Alive and Close may not be set using this property`）。
