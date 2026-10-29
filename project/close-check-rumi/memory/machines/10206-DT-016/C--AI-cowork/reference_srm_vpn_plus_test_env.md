---
name: reference-srm-vpn-plus-test-env
description: SRM VPN Plus Server 測試環境（Rumi916p）的 SSH 連線、Rumi.sh QC3 工具下載/執行方式、選單結構、第 53 項 PPTP/L2TP 測試流程
metadata: 
  node_type: memory
  type: reference
  originSessionId: f2d05e70-5c25-4739-b6ee-f0454814ce21
---

## 測試主機

| 項目 | 值 |
|------|-----|
| DDNS | `Rumi916p.synology.me` |
| 帳號 | `admin1` |
| 密碼 | `Syno1234` |
| SSH Port | 22（預設） |
| 機型 | Synology `synology_braswell_916+`（SRM） |

**注意**：`admin1` 的 home 目錄不存在（SSH 登入會有 chdir 警告，不影響操作）。

## 執行環境限制

- `/` 根目錄與 `/tmp` 都不可寫入/執行（`Permission denied`）
- 本機沒有安裝 `sshpass`；此環境改用 Python `paramiko`（`invoke_shell` + 送指令字串）處理密碼登入的 SSH 互動
- **⚠️ 必須用 root 權限操作**：`admin1` 一般帳號對 `/volume1` 根目錄本身沒有寫入權限，而 `Rumi.sh` 選單第 53 項內部寫死 `cd /volume1/` 才下載 `vpntest.sh`，用 `admin1` 直接跑會 `Permission denied` 導致整個測試失敗。**慣例做法是 SSH 登入後先 `sudo -i` 切換到 root，再執行 `Rumi.sh`**（`sudo -i` 會要求輸入 `admin1` 自己的密碼，不是 root 密碼）。
- **用 root 執行時，直接在 `/volume1` 根目錄操作即可**（root 不受一般權限限制，不需要另外找 shared folder 或建工作子目錄）。`/volume1` 下可能已有其他人測試留下的殘留檔案（`Rumi.sh`、`pppp.txt`、`pptp_result.txt` 等），屬正常現象。
- 這台裝置的共用資料夾（`/volume1/share` 等）並非固定存在，可能隨裝置重置/重複利用而改變，不要假設特定 shared folder 一定存在。
- 這台裝置的 IP 固定是 `10.17.53.13`。**測試進行中不要另開第二條 SSH 連線去診斷**（會打斷正在跑的連線）——詳見 `[[srm-vpn-plus-server]]` skill。

## Rumi.sh（QC3 內部工具）

下載站台：`http://codes.synology.qc/CodeWarehouse/QC3/Rumi/`（`Rumi.sh` 內部變數 `$SeverAdd`）

```bash
sudo -i    # 切換 root（輸入 admin1 自己的密碼）
cd /volume1
wget -N http://codes.synology.qc/CodeWarehouse/QC3/Rumi/Rumi.sh
chmod 755 Rumi.sh
./Rumi.sh
```

執行後選單（節錄，完整見下）：

```
1. Web Station - Web page copy
2. Package Checklist
-------------------------------
41. Install QCscript+New IP Cam tool+String/Monitor System
42. Test site Setting
43. Service Status
44. Service Control
45. Safe Access
46. mantool MAC & SN
47. Enable SSH & Set admin Password
48. Copy Surveillance Index to web
49. Copy ca.crt to web
51. emmc usage check
52. Set admin password to admin
53. PPTP & L2TP test
54. Surveillance IO module/POS db
55. AQ script log check
-------------------------------
60. Open DS telnet & ether awake
61. DD and reboot
62. Install DSM
63. Install Package
64. Downgrade SRM
65. Power Cycle
67. Add VPN Plus S2S config
68. Inter-Assistant to find DS
69. Package Release check
70. Install Surveillance
71. Install VS360HD
========================================
88. Exit
```

**⚠️ 選項 61（DD and reboot）具破壞性**：確認後會對 `/dev/sda`~`/dev/sde` 執行 `dd if=/dev/zero`（清前 32KB，通常是清 partition table）並刪除 pgsql database、reboot。絕不可誤選。

## 第 53 項：PPTP & L2TP test

輸入順序：`Sever IP` → `Sever user` → `Sever Password` → `Sever L2TP pass`

子選單：

| 選項 | 說明 |
|------|------|
| 1 | Test This Server（沿用剛輸入的 IP/帳密，下載並執行 `vpntest.sh`） |
| 2 | Test Another Server with The Same Password（換 IP，帳密不變） |
| 3 | Test Another Server（全部重新輸入） |
| 4 | Test Connecting（不需帳密；純用 `traceroute -I 8.8.8.8` 判斷現有 tunnel，`wget youtube.com` 驗證上網） |
| 88 | Exit（清除下載的 `Rumi*`、`vpntest*` 檔案） |

選項 1–3 都會執行：

```bash
wget -N http://codes.synology.qc/CodeWarehouse/QC3/Rumi/vpntest.sh
chmod 755 vpntest.sh
./vpntest.sh <Server_IP> <User> <Password> <L2TP_PreSharedKey>
```

### vpntest.sh 邏輯

**前置檢查**：讀 `/var/packages/VPNCenter/etc/synovpn.conf`，若這台機器自己有開 `runpptpd`/`runl2tpd`，直接 exit（避免自我測試）。

**PPTP_Test()**：
1. `synowebapi --exec api=SYNO.Core.Network.VPN.PPTP method=create confname="PPTP" server=<IP> user=<user> pass=<pass> port=1194 protocol=udp defgw=true nat=false auth=mschap2 mppe=both`
2. `method=connect`，輪詢最多 5 次（`SYNO.Core.Network.VPN.PPTP method=list additional=["status"]`）確認 `status=connected`
3. `traceroute -I 8.8.8.8` 判斷 tunnel（預期看到 `10.0.0.0` 或 `172.21.0.x` 網段）
4. `wget https://www.youtube.com` 確認能否上網（log 裡有 `saved` 字樣）
5. `method=disconnect`，清暫存檔，輸出 `PPTP check PASS`

**L2TP_Test()**：邏輯相同但多帶 `preshared_key`，輪詢最多 20 次（連線建立較久），tunnel 判斷網段為 `10.2.0.0` 或 `172.21.0.x`。

### 執行測試前必要資訊

要跑選項 1–3（實際建立 VPN 連線）需要一台**目標 VPN Plus Server**（已開啟 PPTP/L2TP）的：
- Server IP
- 帳號
- 密碼
- L2TP pre-shared key

這是測試目標的實際憑證，每次測試前需向使用者確認，不可自行假設。

## 相關檔案

| 檔案 | 路徑 |
|------|------|
| 本機專案 process log | `C:\AI_cowork\SRM\vpn-plus-server\project_process_log.md` |
| Skill 檔 | `skills/srm/srm-vpn-plus-server.md`（claude-skills git repo） |
| Rumi.sh 完整選單索引 | `skills/srm/srm-qc3-tool-index.md` |
