---
title: Free Game Tracker
domain: web-station
topic: free-game
status: active
created: 2026-09-09
script_path: C:\ClaudeCode\work-script\free-games\Update-FreeGames.ps1
output_path: C:\ClaudeCode\work-script\free-games\free-games.html
launcher: C:\ClaudeCode\work-script\free-games\開啟免費遊戲清單.bat
---

# PROJECT — 專案規格

> **2026-10-28 NAS 版**：Node 移植版在 C:\ClaudeCode\work-script\free-games-nas\（generate.js＋	emplate.html），部署於 \\192.168.14.14\web\free-game\，網址 http://192.168.14.14/free-game/。NAS 由 DSM 排程每天跑 
ode /volume1/web/free-game/generate.js /volume1/web/free-game/index.html（待建立）。下面的規格與 regex 仍是兩版共用的依據；PS1 版保留作對照。

## 一句話說明

執行 `Update-FreeGames.ps1` → 抓四個來源的免費遊戲情報 → 生成本機 HTML 看板 → 在預設瀏覽器開啟。

## 執行方式

```powershell
# 雙擊 BAT 或：
powershell -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\free-games\Update-FreeGames.ps1"
# 只生成不開瀏覽器：
.\Update-FreeGames.ps1 -NoOpen
```

## 資料來源

| # | 來源 | 端點 | 取法 | 備註 |
|---|---|---|---|---|
| 1 | **Epic Games** | `https://store-site-backend-static.ak.epicgames.com/freeGamesPromotions?locale=zh-Hant&country=TW&allowCountries=TW` | JSON API，`Invoke-RestMethod` | 無需 auth；過濾 `discountPercentage=0` 且 `endDate > today` |
| 2 | **Steam（巴哈追蹤串）** | `https://forum.gamer.com.tw/C.php?bsn=60599&snA=52381&tnum=4` | HTML scrape，regex | 文章內容 regex 見下；Steam 封面圖用 `cdn.cloudflare.steamstatic.com/steam/apps/{appId}/header.jpg` |
| 3 | **4gamers RSS** | `https://www.4gamers.com.tw/rss` | XML parse | 287KB，50 篇；按關鍵字 + 14 天內過濾（分類 URL 會 308 跳轉，不能用） |
| 4 | **巴哈姆特 Steam 版板** | `https://forum.gamer.com.tw/B.php?bsn=60599` | HTML scrape，tr 行 regex | 保底永遠包含 snA=52381 串 |

## 關鍵 Regex

### Bahamut 文章內容塊

```
(?s)class="c-article__content"[^>]*>(.*?)</div>\s*<(?!div)
```

**邊界說明**：結尾用 `<(?!div)` 而非 `class="c-article__tag`——後者不緊接在 `</div>` 後，用了會 match 失敗。

### Steam 免費遊戲條目（在文章內容字串內）

```
(?:《([^》]+)》\s+)?《([^》]+)》[^0-9]*?(\d+)\s*[月月]\s*(\d+)\s*[日日]\s*([上上][午午]|[下下][午午])\s*(\d+):00[^h]*https://store\.steampowered\.com/app/(\d+)/
```

Groups: 1=中文名, 2=英文名, 3=月, 4=日, 5=上/下午, 6=時, 7=AppID

### Bahamut 版板 tr 行

```
(?s)<tr[^>]*>.*?href="(C\.php\?bsn=60599&snA=(\d+)&tnum=(\d+))"[^>]*>([^<]+)</a>.*?</tr>
```

### 免費遊戲關鍵字（4gamers 過濾）

```
免費|限時|領取|Giveaway|giveaway|試玩|NSO|Game Pass|Prime Gaming|全軟免費|限時免費|免費領取|免費遊戲
```

### 免費遊戲關鍵字（巴哈版板過濾）

```
[免限領][費時取]|Giveaway|giveaway|Free|free game
```

## HTML 輸出結構

- **Section 1**：✨ 現在可以領 —— Epic + Steam 卡片（有圖、截止倒數、領取按鈕）
- **Section 2**：📰 4gamers 限時免費情報 —— 文章連結卡片
- **Section 3**：👑 巴哈姆特 討論串 —— 串標題連結

## 關鍵函式

| 函式 | 作用 |
|---|---|
| `ConvertTo-DeadlineTW` | 中文上/下午 + 時 → DateTime（巴哈 Steam 串用） |
| `Format-Deadline` | DateTime → 顯示文字（⚡ 剩 N 天｜M/D HH:mm 截止） |
| `Format-TimeAgo` | DateTime → 今天/昨天/N 天前 |
| `Get-UrgencyClass` | 剩餘天數 → CSS class（urgent/soon/''） |

## 踩過的坑

### BOM 問題（Big5 系統）

PS1 檔必須是 UTF-8 BOM。Write tool 存出的檔案預設無 BOM → PS 5.1 讀成 Big5 → 中文 parse 失敗（throw 訊息亂碼）。

**補 BOM 步驟**（每次寫入 PS1 後執行）：

```powershell
$path = "C:\ClaudeCode\work-script\free-games\Update-FreeGames.ps1"
$bytes = [System.IO.File]::ReadAllBytes($path)
if ($bytes[0] -ne 0xEF) {
    [System.IO.File]::WriteAllBytes($path, [byte[]](0xEF,0xBB,0xBF) + $bytes)
}
```

HTML 輸出用 `[System.IO.File]::WriteAllText($path, $html, [System.Text.Encoding]::UTF8)`（無 BOM，瀏覽器讀沒問題）。

### HTML Entity 十進位 vs 十六進位

**不能在 PS1 here-string 裡用十六進位 HTML entity**。

- `&#514d;` → 十進位 514（Ȃ）＋字母 d；不是 免（U+514D）
- `&#904a;` → 十進位 904（Έ）＋字母 a；不是 遊（U+904A）

正確做法：template 裡直接寫 Unicode 字元（有 BOM 保護就安全）。

### 4gamers 分類 URL 308 循環

`https://www.4gamers.com.tw/news/category/1118/...` 在 PS1 裡 308 → 相同 URL → 無限跳轉。改用 `/rss` endpoint。

### Invoke-WebRequest Connection header

Headers hashtable 不能含 `Connection` key，會丟 `Keep-Alive and Close may not be set using this property`。
