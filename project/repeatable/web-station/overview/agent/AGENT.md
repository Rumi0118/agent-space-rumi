# AGENT — 新 session 進入點（Web Station 總綱）

1. 讀本頁 → `../runtime/RESUME.md` → `PROJECT.md`。
2. 要動某個子專案，改進該專案自己的 `agent/AGENT.md`。
3. 非瑣碎工作依 root `CONTRACT.md` 開 `plans/<name>/`。

## 紅線

- **不動既有線上服務**：`todo-app`（8001）是使用中的服務；任何修改前先 dry-run、先備份、先問使用者。
- **不把祕密寫進文件**：NAS 上的 `config.json` 等有明文 API key；文件只記「有這個檔、含金鑰」，不抄內容。
- **新服務 port 不可撞 8001**；分配前先看 `PROJECT.md` 的 port 表，並實測該 port 未被佔用。
- **零 npm 依賴優先**（NAS 上有沒有 Node／能不能 npm install 尚未驗證）。
- **文件區分「實測」與「推測」**；沒實測的標「未驗證」，不寫成事實。
- 需要使用者決定時用 AskUserQuestion，不寫文字條列。
- 使用者交代過：不談 git／commit；不動使用者的程式碼除非允許。
