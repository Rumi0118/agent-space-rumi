---
source: STATE.md
source_heading: "待辦 (sub-item: lines 362-386)"
original_date: n/a
status: done
---

- [x] **`synology-git-backend.ps1` 的 `write` action 對含空白的 `-RemotePath` 誤判「remote file is gone」——已解決（此為檢查點條目本身的勾選狀態校正，非本輪新修：根因與修法已在 2026-09-04 O3/O4 redo 完成並驗證，見下方第 371 行「另兩處相同『未加引號』bug」條目與第 346-351 行「根因確認」段落，`Get-RemoteFileHash` 的 `sha256sum '$RemoteFullPath'` 單引號修法已套用到三個實體部署點；本條目先前遺留未勾選純屬記錄疏漏，`07-plans/synology-git-backend-upload-reliability/` Contract 執行時發現並修正，非本輪新增修法）**：2026-09-01 對
  `01-intro/1. git-setup/README.md`（路徑含空白）呼叫 `write` 時，sidecar/存在性檢查那步回報
  ```
  Refusing to write <path> : sidecar exists but remote file is gone.
    remote path:  <fullPath> (does not exist)
  ```
  但遠端檔案其實存在（`read` 剛讀到、baseline sha256 有算出來）。用 `-Force` 繞過後寫入正常，
  代表不是真正的內容衝突，是這支腳本組 remote-existence 檢查指令時對含空白路徑的處理有問題
  （懷疑是該步驟自己組的遠端指令沒有正確 quote 路徑，導致空白把路徑拆成兩段、`test -e` 之類的
  存在性判斷吃到錯的字串而回報不存在；同一支腳本的 `list` action 對同樣含空白路徑用
  `1.\ git-setup` 反斜線跳脫可以列出來，但 `write`/`scp` 那條路徑用一樣的跳脫寫法反而會讓
  `scp` 對端把路徑拆開報 `No such file or directory`，兩個步驟對空白的處理方式不一致，
  需要一併檢查）。
  **修法**：檢查 `write` action 內組出的「確認 remote 是否存在」那段遠端指令與 `scp` 目標路徑的
  quoting 邏輯，讓含空白的 `-RemotePath` 不需要 `-Force` 也能正常寫入；順便確認 `list`／`read`／
  `write`／`scp` 四個路徑組裝點對空白字元的 quoting 是否一致（目前至少 `list`/`read` 能吃原始
  空白、`write` 的存在性檢查不行、`scp` 目標又要求反斜線跳脫，三種行為互相矛盾）。
  （發現於 `01-intro/1. git-setup` README 修訂 session，見對話中的 `git-setup-readme.md` write 呼叫）

  **根因確認（2026-09-01，安裝教學撰寫任務）**：定位到 `Get-RemoteFileHash` 函式（約
  `synology-git-backend.ps1:320-325`），組出的 `$cmd = "sha256sum $RemoteFullPath 2>/dev/null | awk '{print `$1}'"`
  對 `$RemoteFullPath` 沒加引號，含空白路徑會被 remote shell 拆成多個參數，`sha256sum` 吃到
  錯誤的字串而回報「檔案不存在」，這就是 `write` action 的 baseline-guard 對已存在檔案產生
  false negative 的直接原因。**修法**：把 `$RemoteFullPath` 用單引號包起來傳入
  （`sha256sum '$RemoteFullPath'`）。
