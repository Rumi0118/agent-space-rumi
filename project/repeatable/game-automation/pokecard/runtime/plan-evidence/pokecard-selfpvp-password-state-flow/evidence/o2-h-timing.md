# O2(h) 失敗路徑耗時：算式 vs 實測（2026-10-22）

起算點皆為 `set_btn` 被點擊的瞬間（點擊後 `delay=3` 的 sleep 先算進去）。「算式」＝從 `PokeCard.py` 的 `sec`／`delay`／`wait`／`slow_type`（8 字 × `wait(0.5)`＝4 秒）逐項加總，**不是實測**；「harness」＝離線虛擬時鐘（`o2-c-harness-output.txt`），**也不是遊戲實測**；「實測」＝O1 從 log 讀到的 `setup`→`fail`／`setup`→`setup check` 秒數（`o1-findings.md` F8，`o1-attempts.csv`）。

| 路徑 | 修改前（算式） | 修改後（算式） | harness（舊／新） | 歷史實測（O1，舊碼） |
|---|---|---|---|---|
| R4a：對話框 20 秒窗內 host／guest 皆未出現（set_btn 點得到） | 3＋10＋10＋4＋3＋10＋7＝**47** | 3＋10＋10＝**23** | S4：47／23 | `setup`→outer `fail` **47–51 秒**（14 筆，F1／F8） |
| 對話框正常、全部成功（ALLOK） | set_btn delay 3＋host click delay 3＋guest click delay 3＋slow_type 4＋`wait(3)` 3＋ok click delay 3＋`wait(7)` 7＝**26**（元素皆立即可見時） | 同 26（state 0 的 host `find` 在 host 已可見時不耗時間；state 1 的 `wait` 行為相同） | S2：26／26 | `setup`→`setup check` 平均 26.7 秒（min 25／max 38；124 筆） |
| R4b 晚到：host 在 `setup`＋12 秒起可見（host、guest 同時出現） | host wait 10 秒失敗、guest 於 +12 找到 → harness 35 | state 0 host `find` 10 秒落空 → guest `find` 命中 → state 1 host `wait` 命中 → harness 38（**約 +3 秒**） | S4b-1：35／38 | 歷史 4 筆全成功，`setup`→guest Found 為 +14／+15／+15／+15 秒（含 `delay=3`，Q1b＝11／12／12／12） |
| R4b 晚到且 host 圖永不匹配（只有 guest 在 +12 秒起可見） | harness 35 | harness 45（**約 +10 秒**，state 1 多空等 host 10 秒；與取捨 (1) 逐字吻合） | S4b-2：35／45 | 無此情形的歷史證據（4 筆 R4b 的 host Failed 後 guest Found，不知 host 圖是否「永不匹配」） |
| R4c：host 找到、guest 找不到（未成功） | 兩版逐項相同 | 兩版逐項相同 | S7b 對應（guest 缺、ok 在）兩版逐項相同；R4c 實測本身是 guest Failed 後未成功 | `setup`→`fail` 41–42 秒（4 筆） |
| R4e：三圖皆 Found 但 marker 缺 | 3＋3＋3＋4＋3＋3＋7＝26（`wait(7)` 後 marker 未出現） | 同 | S8b：26／26 | `setup`→`fail` 26 秒（4 筆有 outer fail） |

## 說明
1. **只有 R4a 這一類的耗時被縮短（47→23，算式）**；其他路徑兩版算式相同，R4b 晚到路徑新碼反而可能多 +3～+10 秒（取捨 (1)）。
2. F8 實測的 R4a 為 47–51 秒，與舊版算式 47 吻合（多出的 0–4 秒來自 `exists`／螢幕比對耗時與 SikuliX 呼叫開銷，成因不另作推論）。**修改後的 23 秒是算式與離線虛擬時鐘，未經遊戲實測**，專案文件不得寫成「已縮短」，只能寫「離線 harness 行為符合預期」。
3. 失敗路徑縮短後，outer recover（`BackTitle`→重進）可能在同樣時間內發生更多次（取捨 (3)）；本檔不做實測，只作算式分析。
