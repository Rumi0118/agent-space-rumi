# -*- coding: utf-8 -*-
# exits_classify.py -- plan pokecard-claim-completion, O2 classification stage (E0, read-only).
# Input : evidence/exits_raw.txt (G1-G8 raw output, produced by exits_audit.py) + evidence/baseline/PokeCard.py (frozen copy)
# Output: evidence/exits.txt   (commands, raw output, 58 entries, proof greps, counts)
# The classification table CLS below is hand-written (human judgement, E0 draft). disposition column is intentionally blank (Contract line 15).
import re, os, sys, collections, hashlib

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'baseline', 'PokeCard.py')
RAW = os.path.join(HERE, 'exits_raw.txt')
OUT = os.path.join(HERE, 'exits.txt')

data = open(SRC, 'rb').read()
sha = hashlib.sha256(data).hexdigest().upper()
lines = data.decode('utf-8').split('\n')
lines = [l.rstrip('\r') for l in lines]

raw_text = open(RAW, encoding='utf-8').read()
raw_lines = raw_text.split('\n')
# parse the union table at the end of exits_raw.txt
union = collections.OrderedDict()
in_tab = False
for l in raw_lines:
    if l.startswith('line\tinnermost_function'):
        in_tab = True
        continue
    if in_tab and l.strip():
        p = l.split('\t')
        union[int(p[0])] = dict(inner=p[1], top=p[2], gids=p[3], text=p[4])

POST = r'1780563047420|1780843837230|1782816052356|btn_teal'
CHK = r'exists\(|pic_click\(|btn_teal\('

CL_CLOSED = '封閉清單'
CL_CALLER = '呼叫者指示(失敗/未完成路徑return或G2假命中；不在Contract封閉清單)'
CL_SELF = '本人擴充(不在封閉清單，需裁示)'

NA = '不適用（非完成判定）'
# line: (basis, provable, reason_src, reason/note, proof(lo,hi,regex,desc) or None)
CLS = {
 955: (NA, '—', CL_CALLER, '失敗路徑 return False（商店卡在錯誤分頁，已呼叫 BackTitle 回收）', None),
 956: (NA, '—', CL_SELF, '導覽動作 return：回傳 pic_click(1778643797854.png) 結果（進入商店兌換面板步驟的 action 回傳值；該步驟完成由 972 的 check 判定）', None),
 960: (NA, '—', CL_CALLER, '失敗路徑 return False（找不到 1780569059301.png）', None),
 964: (NA, '—', CL_CALLER, '失敗路徑 return False（step2/step3 任一失敗）', None),
 966: ('無', '否', None, '寫 `daily_get done` 的條件僅為 step2 and step3（兩次 pic_click wait：1780563002355.png、1780563024597.png=OK鈕）；條件式內沒有領取後畫面檢查（已兌換樣板 1780563047420.png 在 977/983/986，不在此條件式內）', (958, 966, POST, '_claim_free_gift 958-966 內找不到領取後畫面檢查')),
 967: ('無', '否', None, '`return True` 與 966 同一閘門（step2 and step3 click 序列走完）', (958, 967, POST, '_claim_free_gift 958-967 內找不到領取後畫面檢查')),
 972: ('畫面樣板', '否', None, 'EnterShopRedeemPanel 的 check：exists(1780569123868.png)=進入商店兌換面板狀態，不是領取後狀態', (971, 973, POST, '972 check 式內找不到領取後畫面檢查')),
 977: ('畫面樣板', '是', None, 'ClaimFreeDailyGift 的 check：exists(1780563047420.png 0.80)；該圖內容為「已兌換」（領取後狀態）', None),
 987: ('畫面樣板', '是', None, '`if flow_done or pic_click(1780563047420.png「已兌換」, sec=10)`：條件式內含領取後樣板；注意 `flow_done or` 短路，flow_done 為真時樣板點擊不被評估（flow_done 語意在 common.run_flow，範圍外）', None),
 988: (NA, '—', CL_CALLER, '失敗路徑 return False（flow_done 假且已兌換樣板點擊失敗）', None),
 998: ('無', '否', None, '寫 `daily_reward done` 的條件僅為 pic_click(1780563024597.png=OK鈕) 找到並點擊；沒有領取後畫面檢查。Contract L67 已述：導覽步驟點到確認彈窗，不等於領完。此為舊 daily_reward()，handler 於 1399 已不呼叫它', (995, 998, POST, '_open_reward_track_panel 995-998 內找不到領取後畫面檢查')),
 1001: ('無', '否', None, '`return True` 無條件（註解：找不到不算失敗）；OpenRewardTrackPanel 步驟的 action 永遠回 True', (995, 1001, POST, '_open_reward_track_panel 995-1001 內找不到領取後畫面檢查')),
 1005: (NA, '—', CL_CALLER, '失敗路徑 return False（X 鈕 1778061107345.png 不存在）', None),
 1014: (NA, '—', CL_CALLER, '失敗路徑 return False（1780843837230.png「已獲得所有報酬。」10 秒內沒點到）', None),
 1015: ('畫面樣板', '是', None, '旗標賦值 `daily_reward_claimed=True`；其閘門為 1013 `pic_click(1780843837230.png「已獲得所有報酬。」, sec=10)` 成功（領取後文字樣板）', None),
 1018: ('畫面樣板', '是', None, '`return True`，與 1015 同一閘門（1013 領取後樣板）', None),
 1023: ('旗標', '否', None, 'OpenRewardTrackPanel 的 check：`exists(X 鈕) or acc.get("daily_reward_claimed")`；樣板部分是面板開啟狀態、`or` 旗標分支不看畫面', (1023, 1023, POST, '1023 check 式內找不到領取後畫面檢查')),
 1028: ('旗標', '否', None, 'ClaimAllRewardTracks 的 check：僅 `acc.get("daily_reward_claimed")`；旗標於 1015 設定（閘門＝1013 樣板）', (1028, 1028, POST, '1028 check 式內找不到領取後畫面檢查')),
 1033: (NA, '—', CL_CALLER, '失敗路徑 return False（run_flow 回假）', None),
 1035: ('旗標', '否', None, '`return BackTitle(acc)`：前一行 1032 run_flow 通過（取決於 1028 旗標 check），BackTitle 檢查回到標題畫面，不是領取後畫面', (1032, 1035, POST, '1032-1035 內找不到領取後畫面檢查')),
 1037: (NA, '—', CL_SELF, 'G5 定義行（函式定義，非出口）。變更歷史見本檔 G5 一節', None),
 1045: (NA, '—', CL_CLOSED, 'helper 回傳截圖（snap_row）：helper 回傳截圖／數值', None),
 1048: (NA, '—', CL_CLOSED, 'helper 回傳截圖（snap_header）：helper 回傳截圖／數值', None),
 1058: (NA, '—', CL_CLOSED, 'helper 回傳數值（btn_teal 的青綠像素數 n）：helper 回傳截圖／數值', None),
 1066: (NA, '—', CL_SELF, 'to_left 迴圈內無值 return（列表不再移動時離開；導覽輔助，非完成判定；不是 timeout 早退，故不屬封閉清單）', None),
 1075: ('像素代理', '否', None, 'claim_page 的 `if n < 30: return (0, True)`：n 為點擊前 btn_teal() 的青綠像素數（1073），此出口在任何領取點擊之前就回報 done=True，不經領取', (1072, 1075, r'click\(', '1072-1075 內找不到任何 click：該像素判定發生在領取點擊之前，不是領取後檢查')),
 1093: ('像素代理', '是', None, '`return (done, btn_teal() < 30)`：領取點擊迴圈（1077-1091）之後再讀青綠像素數；為領取後像素檢查（代理：青綠「全部領取」鈕消失）', None),
 1098: ('無', '否', None, '寫 `daily_reward done` 的條件僅為 pic_click(1780563024597.png=OK鈕)；與 998 同型。v2 內此行之後由 1100 exists(X,25) 等面板開啟', (1095, 1098, POST, '_open_reward_track_panel(v2) 1095-1098 內找不到領取後畫面檢查')),
 1102: ('畫面樣板', '否', None, '`return opened`：opened=exists(1778061107345.png X鈕, 25秒)＝面板已開啟狀態，不是領取後狀態', (1095, 1102, POST, '1095-1102 內找不到領取後畫面檢查')),
 1129: (NA, '—', CL_CLOSED, 'helper 回傳數值（walk_pass 回傳 (走訪頁數, 領取次數, 沒領完頁數)）：helper 回傳截圖／數值', None),
 1133: (NA, '—', CL_CALLER, '失敗路徑 return False（X 鈕不存在）', None),
 1139: (NA, '—', CL_CALLER, 'G2 假命中：write_log("DRv2 pass%d visited=%d claims=%d notdone=%d")，命中來自子字串 notdone（Contract L99 已知假命中）', None),
 1141: ('像素代理', '是', None, '`final_ok=True` 位於 `if claims == 0 and notdone == 0 and nv >= 2`；notdone 來自 claim_page 領取後 btn_teal()<30 的像素判定（1093→1127），為領取後像素檢查（代理）；事實：claims==0 的頁多半走 1075 的點擊前 n<30 出口', None),
 1147: (NA, '—', CL_CALLER, '失敗路徑 return False（final_ok 假）', None),
 1148: ('像素代理', '是', None, '旗標賦值 `daily_reward_claimed=True`；閘門＝final_ok（1141 像素代理）', None),
 1149: ('像素代理', '是', None, '`return True`，與 1148 同一閘門（final_ok）', None),
 1154: ('旗標', '否', None, 'v2 OpenRewardTrackPanel 的 check：`exists(X 鈕) or 旗標`；同 1023', (1154, 1154, POST, '1154 check 式內找不到領取後畫面檢查')),
 1159: ('旗標', '否', None, 'v2 ClaimAllTabs 的 check：僅 `acc.get("daily_reward_claimed")`；旗標於 1148 設定（閘門＝final_ok 像素代理）', (1159, 1159, POST, '1159 check 式內找不到領取後畫面檢查')),
 1164: (NA, '—', CL_CALLER, '失敗路徑 return False（run_flow 回假）', None),
 1165: ('旗標', '否', None, '`return BackTitle(acc)`：前一行 1163 run_flow 通過（取決於 1159 旗標 check），BackTitle 檢查回到標題畫面', (1163, 1165, POST, '1163-1165 內找不到領取後畫面檢查')),
 1182: ('無', '否', None, '寫 `mail_receive done` 的條件僅為 pic_click(1780563024597.png=OK鈕)；沒有領取後畫面檢查。兩日 log 中 `mail_receive done` 零次出現（見 exits_table.md）', (1172, 1182, POST, '_open_mail_panel 1172-1182 內找不到領取後畫面檢查')),
 1183: ('無', '否', None, '`return True` 無條件（OpenMailPanel 步驟的 action 永遠回 True）', (1172, 1183, POST, '_open_mail_panel 1172-1183 內找不到領取後畫面檢查')),
 1189: (NA, '—', CL_CALLER, '失敗路徑 return False（X 鈕不存在）', None),
 1191: ('畫面樣板', '是', None, '`if pic_click(1782816052356.png「沒有可領取的道具。」, sec=10): return True`：條件式內含領取後樣板', None),
 1193: (NA, '—', CL_CALLER, '失敗路徑 return False（樣板沒點到，已點 X 鈕）', None),
 1198: ('畫面樣板', '否', None, 'OpenMailPanel 的 check：exists(1778061107345.png X鈕)＝面板已開啟狀態，不是領取後狀態', (1198, 1198, POST, '1198 check 式內找不到領取後畫面檢查')),
 1203: ('畫面樣板', '是', None, 'ClaimAllMail 的 check：exists(1782816052356.png「沒有可領取的道具。」)（Contract L96：mail 路徑唯一的畫面樣板判定）', None),
 1211: ('畫面樣板', '是', None, '`return result`：result=run_flow 結果，轉傳；其完成判定為 1203 領取後樣板（run_flow 語意在 libs\\common.py，範圍外）', None),
 1370: ('計時', '否', None, 'handle_daily_get timeout 分支：`time.time()-acc["status_time"] > SECONDARY_TIMEOUT` 後 `status=STATUS_EXIT`；以計時離開，非領取判定；同時 secondary_timeout=True（1372）', (1366, 1370, CHK, '1366-1370 內找不到任何畫面檢查（exists/pic_click/btn_teal）')),
 1373: (NA, '—', CL_CLOSED, 'timeout 早退的空 return（handle_daily_get）', None),
 1385: (NA, '—', CL_CLOSED, '狀態賦值 STATUS_DAILY_REWARD，同函式另有判定列（1375 `if daily_get(...)`、1379 BackTitle 迴圈）；正常接續 daily_get→daily_reward', None),
 1394: ('計時', '否', None, 'handle_daily_reward timeout 分支：同 1370', (1390, 1394, CHK, '1390-1394 內找不到任何畫面檢查（exists/pic_click/btn_teal）')),
 1397: (NA, '—', CL_CLOSED, 'timeout 早退的空 return（handle_daily_reward）', None),
 1399: ('像素代理', '是', None, 'G5 呼叫點：`if daily_reward_v2(...)` 為 STATUS_MAIL_RECEIVE 的閘門；被呼叫端的領取後判定是像素代理（1093/1141）。G5 finding：此呼叫點變更未取得使用者逐字許可（見本檔 G5 一節）', None),
 1401: (NA, '—', CL_CLOSED, '狀態賦值 STATUS_MAIL_RECEIVE，同函式另有判定列（1399）；正常接續 daily_reward→mail_receive', None),
 1410: ('計時', '否', None, 'handle_mail_receive timeout 分支：同 1370', (1406, 1410, CHK, '1406-1410 內找不到任何畫面檢查（exists/pic_click/btn_teal）')),
 1413: (NA, '—', CL_CLOSED, 'timeout 早退的空 return（handle_mail_receive）', None),
 1416: (NA, '—', CL_CLOSED, '狀態賦值 STATUS_EXIT，同函式另有判定列（1415 `if mail_receive(...)`）；正常接續 mail_receive→exit', None),
}

assert set(CLS) == set(union), (sorted(set(CLS) ^ set(union)))
FINDING_BASIS = {'像素代理', '旗標', '計時', '無'}

out = []
w = out.append
w('# exits.txt -- plan pokecard-claim-completion, O2 (E0 draft; disposition column intentionally blank per Contract L15)')
w('PokeCard.py baseline copy: evidence/baseline/PokeCard.py  sha256=%s  lines=%d' % (sha, len(lines)))
w('Live-file sha256 at E0 start (recorded in baseline_sha256.txt) = A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376')
w('')
w('## Commands (frozen patterns G1-G8, applied by evidence/exits_audit.py with Python re over the baseline copy; function ranges in evidence/baseline/func_ranges.txt)')
w('  G1 return True | G2 write_log\\(.*(done|complete) | G3 _claimed"?\\]?\\s*=\\s*True | G4 \\["status"\\]\\s*=\\s*STATUS_ | G5 daily_reward_v2\\( | G6 "check"\\s*:\\s*lambda | G7 \\breturn\\b | G8 final_ok\\s*=\\s*True')
w('  Cross-check with the Grep tool (ripgrep) over the whole baseline file with the union pattern of G2..G6,G8: in-range hits identical to exits_raw (G2: 966/998/1098/1139/1182; G3: 1015/1148; G4: 1370/1385/1394/1401/1410/1416; G5: 1037/1399; G6: 972/977/1023/1028/1154/1159/1198/1203; G8: 1141); out-of-range hits (e.g. 428-937, 1250-1341, 1425-1589) are excluded by the frozen function ranges.')
w('')
w('## Raw output (verbatim from evidence/exits_raw.txt)')
w(raw_text.rstrip('\n'))
w('')
w('## Classification entries (one per unique hit line; count must equal the union count above)')
w('columns: [n] L行號 | 所屬函式(innermost/top) | G編號 | 判定依據 | 可證明領完 | finding | disposition(空白) ')
w('依據 closed enum = {畫面樣板, 像素代理, 旗標, 計時, 無, 不適用（非完成判定）}; 可證明領完 ∈ {是, 否, —}; "—" only for 依據=不適用.')
w('理由來源 (only for 不適用): 封閉清單 = Contract L103 closed list; 呼叫者指示 = reason supplied by the E0 caller (failure-path returns, G2 false hit), NOT in the Contract closed list; 本人擴充 = executor extension, NOT in the closed list, needs ruling.')
w('')
cnt_basis = collections.Counter()
cnt_prov = collections.Counter()
cnt_src = collections.Counter()
findings = []
for n, ln in enumerate(sorted(CLS), 1):
    basis, prov, src, note, proof = CLS[ln]
    u = union[ln]
    is_find = basis in FINDING_BASIS
    cnt_basis[basis] += 1
    cnt_prov[prov] += 1
    if src:
        cnt_src[src] += 1
    if is_find:
        findings.append(ln)
    w('[%02d] L%d | %s/%s | %s | %s | %s | finding=%s | disposition=' % (n, ln, u['inner'], u['top'], u['gids'], basis, prov, 'Y' if is_find else 'N'))
    w('     excerpt: %d:%s' % (ln, lines[ln - 1]))
    if src:
        w('     理由來源: %s' % src)
    w('     note: %s' % note)
    if prov == '否' or basis == '無':
        assert proof is not None, ln
    if proof:
        lo, hi, rx, desc = proof
        w('     proof-context (verbatim lines %d-%d):' % (lo, hi))
        for k in range(lo, hi + 1):
            w('       %d:%s' % (k, lines[k - 1]))
        w("     proof-grep: grep -nE '%s' baseline/PokeCard.py lines %d-%d" % (rx, lo, hi))
        hits = [k for k in range(lo, hi + 1) if re.search(rx, lines[k - 1])]
        if hits:
            for k in hits:
                w('       %d:%s' % (k, lines[k - 1]))
        else:
            w('       (no match) => %s' % desc)
    w('')

w('## G5 daily_reward_v2: call sites and change history (facts only)')
w('  call sites in PokeCard.py (G5): 1037 (definition), 1399 (handle_daily_reward -> `if daily_reward_v2(account_name, acc):`).')
w('  other .py under Sikulix-new referencing the name: PokeCardTest.sikuli/PokeCardTest.py:12 (comment only; per item it calls handle_daily_reward). No other call site.')
w('  history (source: evidence/baseline/items__todo-daily-reward-rerun-20261031.md):')
w('    2026-11-01 00:41  daily_reward_v2() added to PokeCard.py between daily_reward() and mail_receive(); item says the user explicitly allowed adding it in the same file; at that time it was not called anywhere. Backup D:\\GameKnownGood\\PokeCard\\2026-11-01_0040 (not known-good).')
w('    2026-11-01 00:50  handle_daily_reward call changed from daily_reward(...) to daily_reward_v2(...) (line 1399). Item states: made without re-asking, "not verbatim permitted by the user" (rule 12 requires explicit permission for this step); old daily_reward() body kept.')
w('  G5 finding (Contract L106): the handle_daily_reward -> daily_reward_v2 call-site change (1399) did not obtain verbatim permission (fact per item todo-daily-reward-rerun-20261031 appended section).')
w('')
w('## Counts')
w('  unique hit lines (= entries = checked) = %d' % len(CLS))
w('  per 依據: %s' % dict(cnt_basis))
w('  per 可證明領完: %s' % dict(cnt_prov))
w('  不適用 by 理由來源: %s' % dict(cnt_src))
w('  findings (依據 in {像素代理, 旗標, 計時, 無}) = %d : lines %s' % (len(findings), findings))
w('  findings by 依據: %s' % dict(collections.Counter(CLS[l][0] for l in findings)))
w('  可證明領完=否 lines (%d): %s' % (cnt_prov['否'], [l for l in sorted(CLS) if CLS[l][1] == '否']))
w('  可證明領完=是 lines (%d): %s' % (cnt_prov['是'], [l for l in sorted(CLS) if CLS[l][1] == '是']))
open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('entries', len(CLS), 'findings', len(findings))
print(dict(cnt_basis)); print(dict(cnt_prov)); print(dict(cnt_src))
