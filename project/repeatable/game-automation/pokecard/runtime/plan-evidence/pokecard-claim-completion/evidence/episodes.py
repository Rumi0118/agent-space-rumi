# -*- coding: utf-8 -*-
# episodes.py -- plan pokecard-claim-completion, O1 (E0, read-only audit tool)
# Usage:  python -I episodes.py --raw    -> only print raw end-signature table (stage 1, before exits_table.md)
#         python -I episodes.py          -> full run: episodes.csv, episodes_unattributed.csv, episodes_report.txt
# Rules implemented verbatim from the Contract (v3.2) O1 scope/verification:
#  * logs are read in FILE LINE ORDER, newest first, then reversed to chronological order. Timestamps are NEVER used to sort.
#    (Timestamps are only used to compare windows inside one session; an "unrolled" clock handles the midnight wrap.)
#  * main log account attribution (algorithm 1, frozen): 'accountN run.' sets current account; 'Status: X' / 'X done' belong to
#    the current account; 'PokeCard start' = new session -> account=unknown, all open segments cut.
#  * segment = consecutive same-account same-X Status ticks (X in daily_get/daily_reward/mail_receive) until: that account's
#    different Status, or an 'X done' line, or a timeout line, or session cut / EOF.
#  * Detail failure lines: ClaimAllMail fail -> mail_receive, ClaimFreeDailyGift fail -> daily_get.
#    algorithm 1 = account-sequence method, algorithm 2 = time-window method [first tick, last tick + 70s] same session, any account.
#  * ending classification (fixed order i..v), normal-successor table frozen from Contract line 81.
# No existing game file is touched; input files are only read.
import sys, re, csv, os, io, collections

LOGDIR = r'<DROPBOX-ROOT>\Game\Ankulua\0AutoLog'
OUTDIR = os.path.dirname(os.path.abspath(__file__))
FILES = ['PokeCard_2026-10-30_Log.txt', 'PokeCard_2026-10-31_Log.txt']
FUNCS = ('daily_get', 'daily_reward', 'mail_receive')
FAILMAP = {'ClaimAllMail fail': 'mail_receive', 'ClaimFreeDailyGift fail': 'daily_get'}
NORMAL_NEXT = {'daily_get': 'daily_reward', 'daily_reward': 'mail_receive', 'mail_receive': 'exit'}  # Contract line 81 (frozen)
WIN_PAD = 70  # seconds, algorithm 2

RE_LINE = re.compile(r'^(\d\d):(\d\d):(\d\d)_(.*)$')
RE_RUN = re.compile(r'^account(\d+) run\. #+')
RE_STATUS = re.compile(r'^Status: (\S+)\s*$')
RE_DONE = re.compile(r'^(daily_get|daily_reward|mail_receive) done\s*$')
RE_TIMEOUT = re.compile(r'^account(\d+) (daily_get|daily_reward|mail_receive) timeout -> STATUS_EXIT')
RE_START = re.compile(r'^PokeCard start\.')


def read_lines(path):
    """return list of (fileLineNo, hh, mm, ss, text) in FILE ORDER."""
    out = []
    with io.open(path, 'r', encoding='utf-8-sig', errors='replace') as f:
        for i, raw in enumerate(f, 1):
            raw = raw.rstrip('\r\n')
            m = RE_LINE.match(raw)
            if not m:
                out.append((i, None, None, None, raw))
            else:
                out.append((i, int(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)))
    return out


def chronological(lines):
    """reverse file order (newest-first file) -> chronological; add unrolled seconds (midnight wrap only)."""
    rev = list(reversed(lines))
    res = []
    day = 0
    prev = None
    for (i, h, m, s, txt) in rev:
        if h is None:
            res.append((i, None, None, txt))
            continue
        t = h * 3600 + m * 60 + s
        if prev is not None and t < prev - 6 * 3600:
            day += 1
        prev = t
        res.append((i, t + 86400 * day, '%02d:%02d:%02d' % (h, m, s), txt))
    return res


class Seg(object):
    pass


def fmt(t):
    return '%02d:%02d:%02d' % ((t // 3600) % 24, (t // 60) % 60, t % 60)


def parse_main(fname):
    chron = chronological(read_lines(os.path.join(LOGDIR, fname)))
    session = 0
    cur = None
    open_seg = {}          # acc -> Seg
    segs = []
    status_ev = collections.defaultdict(list)  # (session, acc) -> [(seq, status, t, fileline)]
    seq = 0
    unattr = []
    anomalies = []
    session_start = {0: None}
    session_last_t = {}
    for (ln, t, hms, txt) in chron:
        if t is None:
            continue
        seq += 1
        session_last_t[session] = t
        if RE_START.match(txt):
            for acc, sg in list(open_seg.items()):
                sg.end_kind = 'cut'; sg.end_seq = seq
            open_seg = {}
            session += 1
            cur = None
            session_start[session] = (hms, ln)
            continue
        m = RE_RUN.match(txt)
        if m:
            cur = m.group(1)
            continue
        m = RE_STATUS.match(txt)
        if m:
            x = m.group(1)
            if cur is None:
                unattr.append((fname, 'main', ln, hms, txt, 'Status line, account unknown (after PokeCard start, before first accountN run.)'))
                continue
            status_ev[(session, cur)].append((seq, x, t, ln))
            sg = open_seg.get(cur)
            if x in FUNCS:
                if sg is not None and sg.func == x:
                    sg.ticks.append((seq, t, ln))
                else:
                    if sg is not None:
                        sg.end_kind = 'nextstatus'; sg.end_seq = seq
                    sg = Seg(); sg.file = fname; sg.session = session; sg.acc = cur; sg.func = x
                    sg.ticks = [(seq, t, ln)]; sg.end_kind = None; sg.end_seq = None; sg.done_line = None; sg.timeout_line = None
                    open_seg[cur] = sg; segs.append(sg)
            else:
                if sg is not None:
                    sg.end_kind = 'nextstatus'; sg.end_seq = seq
                    del open_seg[cur]
            if x in FUNCS:
                pass
            continue
        m = RE_DONE.match(txt)
        if m:
            x = m.group(1)
            if cur is None:
                unattr.append((fname, 'main', ln, hms, txt, 'done line, account unknown'))
                continue
            sg = open_seg.get(cur)
            if sg is not None and sg.func == x:
                sg.end_kind = 'done'; sg.end_seq = seq; sg.done_line = (ln, hms)
                del open_seg[cur]
            else:
                anomalies.append('%s main L%d %s: "%s" attributed to account%s but no open %s segment (open=%s)' % (
                    fname, ln, hms, txt, cur, x, sg.func if sg else None))
            continue
        m = RE_TIMEOUT.match(txt)
        if m:
            a, x = m.group(1), m.group(2)
            sg = open_seg.get(a)
            if sg is not None and sg.func == x:
                sg.end_kind = 'timeout'; sg.end_seq = seq; sg.timeout_line = (ln, hms)
                del open_seg[a]
            else:
                anomalies.append('%s main L%d %s: "%s" but no open %s segment for account%s' % (fname, ln, hms, txt, x, a))
            continue
    for acc, sg in open_seg.items():
        sg.end_kind = 'eof'; sg.end_seq = None
    # session numbering: sessions are 0.. ; session 0 = lines before first 'PokeCard start' (if any chronological lines exist)
    return segs, status_ev, unattr, anomalies, session_start, session_last_t, session


def parse_detail(fname):
    chron = chronological(read_lines(os.path.join(LOGDIR, 'Detail', fname)))
    session = 0
    cur = None
    fails = []
    unattr = []
    for (ln, t, hms, txt) in chron:
        if t is None:
            continue
        if RE_START.match(txt):
            session += 1
            cur = None
            continue
        m = RE_RUN.match(txt)
        if m:
            cur = m.group(1)
            continue
        for key, func in FAILMAP.items():
            if txt.strip() == key:
                fails.append({'file': fname, 'line': ln, 't': t, 'hms': hms, 'session': session, 'type': key, 'func': func, 'acc': cur})
    return fails


def classify(sg, next_status, reentry_any):
    # fixed order (i)..(v)
    if sg.end_kind == 'timeout':
        return 'timeout->STATUS_EXIT'
    if sg.end_kind == 'eof':
        return '無結尾(檔案結束)'
    if sg.end_kind == 'cut':
        return 'session切斷'
    if sg.end_kind == 'done' and reentry_any:
        return 'done後同帳號再入同函式'
    if next_status is not None and NORMAL_NEXT.get(sg.func) == next_status:
        if len(sg.ticks) == 1 and sg.fails1 == 0:
            return '一次完成'
        return '多tick完成'
    return '被取代'


def main():
    raw_only = '--raw' in sys.argv
    all_rows = []
    all_unattr = []
    report = []
    anomalies_all = []
    stats = {}
    for fname in FILES:
        segs, status_ev, unattr, anomalies, sess_start, sess_last, nsess = parse_main(fname)
        fails = parse_detail(fname)
        all_unattr.extend(unattr)
        anomalies_all.extend(anomalies)
        # next status per segment
        for sg in segs:
            evs = status_ev[(sg.session, sg.acc)]
            last_seq = sg.ticks[-1][0]
            nxt = [e for e in evs if e[0] > last_seq]
            sg.next_status = nxt[0][1] if nxt else None
            sg.next_status_t = nxt[0][2] if nxt else None
            sg.next_status_line = nxt[0][3] if nxt else None
            # any later same-function tick of same account in same session
            sg.reentry_any = any(e[1] == sg.func for e in nxt)
            sg.reentry_imm = bool(nxt and nxt[0][1] == sg.func)
            sg.first_t = sg.ticks[0][1]; sg.last_t = sg.ticks[-1][1]
            if sg.next_status_t is not None:
                sg.win_end1 = sg.next_status_t          # exclusive
            else:
                sg.win_end1 = sess_last.get(sg.session, sg.last_t) + 1  # session end (inclusive of last logged second)
            sg.win_end2 = sg.last_t + WIN_PAD           # inclusive
        # algorithm 1
        assigned = {}  # fail line -> list of seg
        unassigned_fail1 = []
        multi = []
        for f in fails:
            f['seg1'] = None
            if f['acc'] is None:
                unassigned_fail1.append((f, 'account unknown (no preceding accountN run. in session)'))
                continue
            cands = [sg for sg in segs if sg.session == f['session'] and sg.acc == f['acc'] and sg.func == f['func']
                     and sg.first_t <= f['t'] < sg.win_end1]
            if len(cands) == 1:
                f['seg1'] = cands[0]
            elif len(cands) > 1:
                f['seg1'] = cands[0]; multi.append((f, cands))
            else:
                unassigned_fail1.append((f, 'no same-account same-function segment window contains it'))
        for sg in segs:
            sg.fail1_lines = [f for f in fails if f['seg1'] is sg]
            sg.fails1 = len(sg.fail1_lines)
            sg.fail2_lines = [f for f in fails if f['session'] == sg.session and f['func'] == sg.func
                              and sg.first_t <= f['t'] <= sg.win_end2]
            sg.fails2 = len(sg.fail2_lines)
            unas_ids = set(id(f) for f, _ in unassigned_fail1)
            sg.unattr_n = len([f for f in sg.fail2_lines if id(f) in unas_ids])
        # classification
        for sg in segs:
            sg.ending = classify(sg, sg.next_status, sg.reentry_any)
        stats[fname] = dict(segs=segs, fails=fails, unassigned_fail1=unassigned_fail1, multi=multi,
                            sess_start=sess_start, sess_last=sess_last, nsess=nsess)
        for (f, why) in unassigned_fail1:
            all_unattr.append((fname, 'detail', f['line'], f['hms'], f['type'], 'algo1 unassigned: ' + why))

    # ---- raw end signatures (stage 1) ----
    sig = collections.OrderedDict()
    for fname in FILES:
        for sg in stats[fname]['segs']:
            k = (sg.func, sg.end_kind, sg.next_status if sg.end_kind in ('done', 'nextstatus', 'timeout') else '-',
                 'reentry_same_func' if sg.reentry_any else '')
            sig.setdefault(k, []).append(sg)
    lines = []
    lines.append('# raw end-signature table (data only, no classification applied)')
    lines.append('func | end_kind(from log line) | next Status of same account (same session) | later same-func tick | n segments | examples(file:first tick-last tick x ticks, acc)')
    for k, lst in sorted(sig.items(), key=lambda kv: (kv[0][0], str(kv[0][1]), str(kv[0][2]))):
        ex = '; '.join('%s %s-%s x%d a%s' % (s.file[9:19], fmt(s.first_t), fmt(s.last_t), len(s.ticks), s.acc) for s in lst[:3])
        lines.append('%s | %s | %s | %s | %d | %s' % (k[0], k[1], k[2], k[3] or '-', len(lst), ex))
    if raw_only:
        print('\n'.join(lines))
        return

    # ---- overlap groups (cross-account, same function, same session, algorithm-2 windows overlap) ----
    group_rep = []
    in_group = set()
    for fname in FILES:
        segs = stats[fname]['segs']
        parent = {}
        def find(a):
            while parent.setdefault(a, a) != a:
                parent[a] = parent[parent[a]]; a = parent[a]
            return a
        for i, a in enumerate(segs):
            for j in range(i + 1, len(segs)):
                b = segs[j]
                if a.session == b.session and a.func == b.func and a.acc != b.acc and a.first_t <= b.win_end2 and b.first_t <= a.win_end2:
                    parent[find(i)] = find(j)
        comps = collections.defaultdict(list)
        for i, a in enumerate(segs):
            if i in parent:
                comps[find(i)].append(i)
        for root, idxs in comps.items():
            idxs = sorted(idxs)
            if len(idxs) < 2:
                continue
            members = [segs[i] for i in idxs]
            u1 = set(f['line'] for s in members for f in s.fail1_lines)
            u2 = set(f['line'] for s in members for f in s.fail2_lines)
            for s in members:
                in_group.add(id(s))
            group_rep.append((fname, members, u1, u2))

    # ---- rows ----
    sess_label = {}
    for fname in FILES:
        for sidx in range(0, stats[fname]['nsess'] + 1):
            ss = stats[fname]['sess_start'].get(sidx)
            sess_label[(fname, sidx)] = 's%d@%s' % (sidx, ss[0] if ss else 'file-start(no PokeCard start line)')
    rows = []
    mismatch = []
    for fname in FILES:
        for n, sg in enumerate(stats[fname]['segs'], 1):
            note = []
            if sg.fails1 != sg.fails2:
                if id(sg) in in_group:
                    note.append('algo1!=algo2 but member of declared cross-account overlap group (compared as union)')
                else:
                    note.append('MISMATCH algo1=%d algo2=%d (non-overlap segment)' % (sg.fails1, sg.fails2))
                    mismatch.append(sg)
            if sg.end_kind == 'done' and sg.reentry_any and not sg.reentry_imm:
                note.append('re-entry is later, not the immediately next Status of the account')
            if sg.end_kind == 'done':
                note.append('done line at %s (L%d)' % (sg.done_line[1], sg.done_line[0]))
            if sg.end_kind == 'timeout':
                note.append('timeout line at %s (L%d)' % (sg.timeout_line[1], sg.timeout_line[0]))
            if sg.end_kind in ('nextstatus', 'done', 'timeout'):
                note.append('next Status=%s' % sg.next_status)
            rows.append({
                '來源檔': fname, 'session起始': sess_label[(fname, sg.session)], 'session_idx': sg.session,
                '序號': n, '帳號': 'account' + sg.acc, '函式': sg.func,
                '首tick': fmt(sg.first_t), '末tick': fmt(sg.last_t), 'tick數': len(sg.ticks),
                '首tick檔案行': sg.ticks[0][2], '末tick檔案行': sg.ticks[-1][2],
                'Detail失敗行數_算法一': sg.fails1, 'Detail失敗行數_算法二': sg.fails2, '未歸屬行數': sg.unattr_n,
                '結尾': sg.ending, 'disposition': '', '備註': '; '.join(note)})
    # ---- write csv ----
    cols = ['來源檔', 'session起始', 'session_idx', '序號', '帳號', '函式', '首tick', '末tick', 'tick數', '首tick檔案行', '末tick檔案行',
            'Detail失敗行數_算法一', 'Detail失敗行數_算法二', '未歸屬行數', '結尾', 'disposition', '備註']
    with io.open(os.path.join(OUTDIR, 'episodes.csv'), 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in rows:
            w.writerow(r)
    with io.open(os.path.join(OUTDIR, 'episodes_unattributed.csv'), 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f)
        w.writerow(['來源檔', '主/Detail', '檔案行', '時間', '內容', '原因'])
        for r in all_unattr:
            w.writerow(r)

    # ---- report ----
    R = []
    R.append('# episodes_report (generated by episodes.py)')
    R.append('total episodes N = %d' % len(rows))
    for fname in FILES:
        st = stats[fname]
        R.append('file %s: segments=%d  failure lines (Detail, ClaimAllMail/ClaimFreeDailyGift)=%d  sessions(by PokeCard start)=%d' % (
            fname, len(st['segs']), len(st['fails']), st['nsess']))
    R.append('column definition: 未歸屬行數 (per row) = failure lines of the same function inside the row\'s algorithm-2 window that algorithm 1 left unassigned to any segment')
    R.append('## tick reconciliation: raw "Status: X" line count in main log vs sum of segment ticks')
    for fname in FILES:
        raw_cnt = collections.Counter()
        for (_i, _h, _m, _s, txt) in read_lines(os.path.join(LOGDIR, fname)):
            mm = RE_STATUS.match(txt)
            if mm and mm.group(1) in FUNCS:
                raw_cnt[mm.group(1)] += 1
        for fn in FUNCS:
            sm = sum(len(s.ticks) for s in stats[fname]['segs'] if s.func == fn)
            R.append('  %s %s: raw Status lines=%d, segment ticks=%d, equal=%s' % (fname, fn, raw_cnt[fn], sm, raw_cnt[fn] == sm))
    ec = collections.Counter(r['結尾'] for r in rows)
    R.append('ending distribution (all): ' + ', '.join('%s=%d' % kv for kv in sorted(ec.items())))
    for fn in FUNCS:
        c = collections.Counter(r['結尾'] for r in rows if r['函式'] == fn)
        R.append('  %s: ' % fn + ', '.join('%s=%d' % kv for kv in sorted(c.items())))
    R.append('non-"一次完成" rows (findings) = %d' % len([r for r in rows if r['結尾'] != '一次完成']))
    R.append('unattributed items (episodes_unattributed.csv) = %d' % len(all_unattr))
    R.append('anomalies: %d' % len(anomalies_all))
    for a in anomalies_all:
        R.append('  ' + a)
    for fname in FILES:
        for f, cands in stats[fname]['multi']:
            R.append('  multi-candidate algo1 failure: %s L%d %s -> %d segments' % (fname, f['line'], f['hms'], len(cands)))
    # equal-second collisions (failure time == window end of a same-account segment)
    coll = 0
    for fname in FILES:
        for f in stats[fname]['fails']:
            for sg in stats[fname]['segs']:
                if sg.session == f['session'] and sg.acc == f['acc'] and sg.func == f['func'] and f['t'] == sg.win_end1 and sg.next_status_t is not None:
                    coll += 1
                    R.append('  equal-second collision (failure at window end of same-account segment): %s L%d %s' % (fname, f['line'], f['hms']))
    R.append('equal-second collisions = %d' % coll)
    R.append('')
    R.append('## overlap groups (cross-account, same function, same session, algo-2 windows overlap)')
    for (fname, members, u1, u2) in group_rep:
        R.append('%s group func=%s: members=%s  | union algo1 = %d lines, union algo2 = %d lines, same set=%s' % (
            fname, members[0].func, ['a%s %s-%s' % (s.acc, fmt(s.first_t), fmt(s.last_t)) for s in members], len(u1), len(u2), u1 == u2))
        R.append('    algo1 union lines: %s' % sorted(u1))
        R.append('    algo2 union lines: %s' % sorted(u2))
        for ln in sorted(u1 | u2):
            f = [x for x in stats[fname]['fails'] if x['line'] == ln][0]
            R.append('      Detail L%d %s %s acc=%s' % (ln, f['hms'], f['type'], f['acc']))
    R.append('')
    R.append('## non-overlap per-segment algo1 vs algo2 mismatches: %d' % len(mismatch))
    for sg in mismatch:
        R.append('  %s a%s %s %s-%s algo1=%d algo2=%d' % (sg.file, sg.acc, sg.func, fmt(sg.first_t), fmt(sg.last_t), sg.fails1, sg.fails2))
        l1 = set(f['line'] for f in sg.fail1_lines); l2 = set(f['line'] for f in sg.fail2_lines)
        R.append('     only algo1: %s ; only algo2: %s' % (sorted(l1 - l2), sorted(l2 - l1)))
        for ln in sorted(l1 ^ l2):
            f = [x for x in stats[sg.file]['fails'] if x['line'] == ln][0]
            R.append('       Detail L%d %s %s acc=%s' % (ln, f['hms'], f['type'], f['acc']))
    R.append('')
    R.append('## failure-line totals per file / type / account(algo1 chain) / assigned')
    for fname in FILES:
        c = collections.Counter((f['type'], f['acc'], 'assigned' if f['seg1'] else 'UNASSIGNED') for f in stats[fname]['fails'])
        for k, v in sorted(c.items(), key=lambda kv: str(kv[0])):
            R.append('  %s %s acc=%s %s : %d' % (fname, k[0], k[1], k[2], v))
    # ---- anchors ----
    R.append('')
    R.append('## ANCHOR CHECKS (values from Contract; NOT tuned)')
    def find_seg(fname, acc, func, first, last):
        for sg in stats[fname]['segs']:
            if sg.acc == acc and sg.func == func and fmt(sg.first_t) == first and fmt(sg.last_t) == last:
                return sg
        return None
    chk = []
    f30, f31 = FILES
    a1 = find_seg(f30, '2', 'mail_receive', '16:28:45', '16:42:50')
    if a1:
        tot = len([f for f in stats[f30]['fails'] if f['type'] == 'ClaimAllMail fail'])
        a1_acc2 = len([f for f in stats[f30]['fails'] if f['type'] == 'ClaimAllMail fail' and f['acc'] == '2' and f['seg1'] is a1])
        acc2_all = len([f for f in stats[f30]['fails'] if f['type'] == 'ClaimAllMail fail' and f['acc'] == '2'])
        acc1_all = [f for f in stats[f30]['fails'] if f['type'] == 'ClaimAllMail fail' and f['acc'] == '1']
        w = '%s..%s' % (fmt(a1.first_t), fmt(a1.win_end2))
        chk.append(('A1 segment found (10-30 account2 mail_receive 16:28:45-16:42:50)', True, 'found'))
        chk.append(('A1 ticks == 35', len(a1.ticks) == 35, len(a1.ticks)))
        chk.append(('A1 ending == timeout->STATUS_EXIT', a1.ending == 'timeout->STATUS_EXIT', a1.ending))
        chk.append(('A1 Detail ClaimAllMail fail whole file == 35', tot == 35, tot))
        chk.append(('A1 algo1 attributed account2 (in this segment) == 34', a1.fails1 == 34, a1.fails1))
        chk.append(('A1 algo1 account2-attributed ClaimAllMail fails in whole file (informational; Contract says 34)', acc2_all == 34, acc2_all))
        chk.append(('A1 algo1 account1 ClaimAllMail fail == 1 at 16:23:13', len(acc1_all) == 1 and acc1_all[0]['hms'] == '16:23:13',
                    [(x['hms'], x['line']) for x in acc1_all]))
        chk.append(('A1 algo2 window [16:28:45,16:44:00] == 34', a1.fails2 == 34 and w == '16:28:45..16:44:00', '%s -> %d' % (w, a1.fails2)))
    else:
        chk.append(('A1 segment found', False, 'NOT FOUND'))
    a2a = find_seg(f31, '1', 'daily_reward', '15:56:19', '16:00:34')
    a2b = find_seg(f31, '1', 'daily_reward', '16:01:29', '16:10:25')
    t41 = [sg for sg in stats[f31]['segs'] if sg.acc == '1' and sg.func == 'daily_reward' and sg.first_t >= a2a.first_t and sg.last_t <= (a2b.last_t if a2b else 0)] if a2a else []
    chk.append(('A2a found 15:56:19-16:00:34', a2a is not None, 'found' if a2a else 'NOT FOUND'))
    if a2a:
        chk.append(('A2a ticks == 8', len(a2a.ticks) == 8, len(a2a.ticks)))
        chk.append(('A2a ending == done後同帳號再入同函式', a2a.ending == 'done後同帳號再入同函式', a2a.ending))
        chk.append(('A2a done line at 16:00:53', a2a.done_line and a2a.done_line[1] == '16:00:53', a2a.done_line))
    chk.append(('A2b found 16:01:29-16:10:25', a2b is not None, 'found' if a2b else 'NOT FOUND'))
    if a2b:
        chk.append(('A2b ticks == 33', len(a2b.ticks) == 33, len(a2b.ticks)))
        chk.append(('A2b ending == timeout->STATUS_EXIT', a2b.ending == 'timeout->STATUS_EXIT', a2b.ending))
    if a2a and a2b:
        chk.append(('A2 total ticks 8+33 == 41 (account1 daily_reward 15:56:19..16:10:25)', len(a2a.ticks) + len(a2b.ticks) == 41,
                    len(a2a.ticks) + len(a2b.ticks)))
    # A3
    a3 = [sg for sg in stats[f30]['segs'] if sg.acc == '2' and sg.func == 'daily_reward' and sg.end_kind == 'done' and sg.done_line and sg.done_line[1] == '16:22:50']
    chk.append(('A3 10-30 account2 daily_reward segment closed by done at 16:22:50 exists', len(a3) == 1, len(a3)))
    if len(a3) == 1:
        s = a3[0]
        nxt = [x for x in stats[f30]['segs'] if x.acc == '2' and x.func == 'daily_reward' and x.session == s.session and x.first_t > s.last_t]
        chk.append(('A3 ending == done後同帳號再入同函式', s.ending == 'done後同帳號再入同函式', s.ending))
        chk.append(('A3 re-entry first tick == 16:23:14', bool(nxt) and fmt(nxt[0].first_t) == '16:23:14', fmt(nxt[0].first_t) if nxt else None))
        chk.append(('A3 re-entry segment ticks (informational: "several")', True, len(nxt[0].ticks) if nxt else None))
    # overlap groups
    for tag, fname, expect in (('10-30 daily_get group', f30, 3), ('10-31 daily_get group', f31, 2)):
        g = [x for x in group_rep if x[0] == fname and x[1][0].func == 'daily_get']
        if len(g) == 1:
            chk.append((tag + ' union algo1==algo2==%d' % expect, len(g[0][2]) == expect and len(g[0][3]) == expect and g[0][2] == g[0][3],
                        'algo1=%d algo2=%d same=%s' % (len(g[0][2]), len(g[0][3]), g[0][2] == g[0][3])))
        else:
            chk.append((tag + ' found exactly one', False, 'groups found = %d' % len(g)))
    # 10-31 account2 mail_receive 15:59:03-16:00:55
    k = find_seg(f31, '2', 'mail_receive', '15:59:03', '16:00:55')
    chk.append(('known example: 10-31 account2 mail_receive 15:59:03-16:00:55 found', k is not None, 'found' if k else 'NOT FOUND'))
    if k:
        chk.append(('  ticks==4', len(k.ticks) == 4, len(k.ticks)))
        chk.append(('  algo1 fails==3', k.fails1 == 3, k.fails1))
        chk.append(('  ending==多tick完成', k.ending == '多tick完成', k.ending))
        chk.append(('  no timeout line (end_kind != timeout)', k.end_kind != 'timeout', k.end_kind))
    ok_all = True
    for (name, ok, val) in chk:
        R.append('[%s] %s   (value: %s)' % ('PASS' if ok else 'FAIL', name, val))
        ok_all = ok_all and ok
    R.append('ALL ANCHORS PASS = %s' % ok_all)
    R.append('')
    R.extend(lines)
    R.append('')
    R.append('## Contract line-81 normal-successor table used (frozen): %r' % NORMAL_NEXT)
    with io.open(os.path.join(OUTDIR, 'episodes_report.txt'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(R) + '\n')
    print('\n'.join(R))


if __name__ == '__main__':
    main()
