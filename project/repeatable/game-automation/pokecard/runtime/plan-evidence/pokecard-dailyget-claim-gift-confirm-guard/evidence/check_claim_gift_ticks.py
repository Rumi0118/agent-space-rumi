# -*- coding: utf-8 -*-
# O5 tick 分類器（Jython 2.7 / Python 2 語法）。
# 用法：jython check_claim_gift_ticks.py <detail_log> <label> [min_time HH:MM:SS|-] [shots_dir|-]
#   detail_log：Detail\PokeCard_<遊戲日>_Log.txt（最新在上；腳本內自行反轉成時間順序）
#   min_time：新 run 時間下界（修後 PokeCard.py mtime 的 HH:MM:SS）；取「時間不早於它的最後一次 `PokeCard start.`」為 run 起點，
#             只計該行之後的 tick。'-' 表示不設下界、整檔皆計（基線用）。限制：只比較同一遊戲日內的時分秒。
#   shots_dir：Detail 截圖目錄，用來掃 *_RebootRemote*.png 與 *DGDone*.png；'-' 略過。
# 退出碼：有無法分類的 daily_get tick → 2；R4 筆數另行輸出，GREEN 判定由人依 Contract O5 (a)(b) 做。
import sys, re, os, io

path, label = sys.argv[1], sys.argv[2]
min_time = sys.argv[3] if len(sys.argv) > 3 else '-'
shots = sys.argv[4] if len(sys.argv) > 4 else '-'

raw = io.open(path, 'r', encoding='utf-8', errors='replace').read().splitlines()
lines = list(reversed(raw))  # 時間順序

TS = re.compile(r'^(\d\d:\d\d:\d\d)_(.*)$')
RUN = re.compile(r'^(account\d+) run\. #+')
START_RE = re.compile(r'PokeCard start\. x+')


def tsec(s):
    h, m, sec = s.split(':')
    return int(h) * 3600 + int(m) * 60 + int(sec)

start_idx = 0
start_time = '-'
if min_time != '-':
    cand = []
    for i, l in enumerate(lines):
        if START_RE.search(l):
            m = re.match(r'^(\d\d:\d\d:\d\d)_', l)
            t = m.group(1) if m else None
            if t is None:
                # 第一行可能是「<殘字>HH:MM:SS_PokeCard start.」形式，改用行內第一個時間戳
                m2 = re.search(r'(\d\d:\d\d:\d\d)_', l)
                t = m2.group(1) if m2 else None
            if t is not None and tsec(t) >= tsec(min_time):
                cand.append((i, t))
    if not cand:
        sys.stdout.write("NO_NEW_RUN: 找不到時間 >= %s 的 `PokeCard start.` 行，O5 維持 RED\n" % min_time)
        sys.exit(3)
    start_idx, start_time = cand[-1]
sys.stdout.write("INPUT path=%s lines=%d label=%s min_time=%s run_start_line=%d run_start_time=%s\n" % (
    path, len(lines), label, min_time, start_idx + 1, start_time))

# 切 tick
ticks = []  # dict
cur = None
for i in range(start_idx, len(lines)):
    l = lines[i]
    m = TS.match(l)
    msg = m.group(2) if m else l
    t = m.group(1) if m else ''
    r = RUN.match(msg)
    if r:
        if cur is not None:
            ticks.append(cur)
        cur = {'acc': r.group(1), 'time': t, 'status': None, 'body': []}
        continue
    if cur is not None:
        if msg.startswith('Status: ') and cur['status'] is None:
            cur['status'] = msg[len('Status: '):].strip()
        cur['body'].append((t, msg))
if cur is not None:
    ticks.append(cur)

S2 = '1780563002355.png'
S3 = '1780563024597.png'
S1 = '1780569059301.png'


def feats(tk):
    b = [m for (_, m) in tk['body']]
    f = {}
    f['stage_hit'] = any(x.strip() == 'current stage = ClaimFreeDailyGift' for x in b)
    f['run_claim'] = any(x.strip() == 'run ClaimFreeDailyGift' for x in b)
    f['step1'] = any(('[exist] Found' in x and S1 in x) for x in b)
    f['step2'] = any(('[wait] Found' in x and S2 in x) for x in b)
    f['step3'] = any(('[wait] Found' in x and S3 in x) for x in b)
    f['fail2'] = any(('[wait]' in x and 'Failed' in x and S2 in x) for x in b)
    f['fail3'] = any(('[wait]' in x and 'Failed' in x and S3 in x) for x in b)
    f['claim_fail'] = any(x.strip() == 'ClaimFreeDailyGift fail' for x in b)
    f['done'] = any(x.strip() == 'daily_get done' for x in b)
    return f


def classify(f):
    if f['done'] and not (f['step2'] and f['step3']):
        return 'R4'
    if f['run_claim'] and f['step2'] and f['step3'] and f['done']:
        return 'R1'
    if f['run_claim'] and (not f['done']) and (f['claim_fail'] or f['fail2'] or f['fail3']):
        return 'R2'
    if (not f['run_claim']) and (not f['done']):
        return 'R3'
    return None

counts = {'R1': 0, 'R2': 0, 'R3': 0, 'R4': 0}
unclassified = []
rows = []
for idx, tk in enumerate(ticks):
    if tk['status'] != 'daily_get':
        continue
    f = feats(tk)
    cls = classify(f)
    nxt = None
    for tk2 in ticks[idx + 1:]:
        if tk2['acc'] == tk['acc']:
            nxt = tk2['status']
            break
    row = "TICK %s %s class=%s stage_hit=%s run_claim=%s step1=%s step2=%s step3=%s done=%s fail2=%s fail3=%s claim_fail=%s next_status=%s" % (
        tk['acc'], tk['time'], cls, f['stage_hit'], f['run_claim'], f['step1'], f['step2'], f['step3'],
        f['done'], f['fail2'], f['fail3'], f['claim_fail'], nxt)
    sys.stdout.write(row + "\n")
    if cls is None:
        unclassified.append(row)
    else:
        counts[cls] += 1

sys.stdout.write("COUNTS R1=%d R2=%d R3=%d R4=%d unclassified=%d daily_get_ticks=%d\n" % (
    counts['R1'], counts['R2'], counts['R3'], counts['R4'], len(unclassified),
    counts['R1'] + counts['R2'] + counts['R3'] + counts['R4'] + len(unclassified)))
if unclassified:
    sys.stdout.write("ERROR 以下 tick 無法歸入 R1-R4（不得略過）：\n")
    for r in unclassified:
        sys.stdout.write("  " + r + "\n")

# 資訊性掃描（F2／F6）：範圍 = run 起點之後
KEYS = ['EnterGame Reboot.bat', 'daily_get timeout', 'RunSelfPVP: secondary phase timed out', 'BackTitle WhileForceBreak_Reboot']
sys.stdout.write("SCAN (資訊性，範圍=run 起點之後的 log 行)\n")
for k in KEYS:
    hits = []
    for i in range(start_idx, len(lines)):
        if k in lines[i]:
            hits.append((i + 1, lines[i][:120]))
    sys.stdout.write("  KEY %r hits=%d\n" % (k, len(hits)))
    for (n, s) in hits:
        sys.stdout.write("    line %d: %s\n" % (n, s))

if shots != '-':
    names = sorted(os.listdir(shots))
    lo = tsec(min_time) if min_time != '-' else -1

    def shot_time_ok(nm):
        m = re.match(r'^(\d\d)(\d\d)(\d\d)_', nm)
        if not m:
            return False
        return (int(m.group(1)) * 3600 + int(m.group(2)) * 60 + int(m.group(3))) >= lo
    for pat in ('RebootRemote', 'DGDone'):
        hit = [n for n in names if pat in n and shot_time_ok(n)]
        sys.stdout.write("  SHOTS %s count=%d\n" % (pat, len(hit)))
        for n in hit:
            sys.stdout.write("    %s\n" % n)

sys.exit(2 if unclassified else 0)
