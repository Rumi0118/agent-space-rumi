# -*- coding: utf-8 -*-
# O3 邏輯層模擬（Jython 2.7）：載入 PokeCard.py 的 daily_get 原始碼與 libs/common.py 的 detect_stage/run_flow 原始碼，
# 以替身環境跑 S1-S5。不是真實遊戲。用法：jython simulate_claim_gift.py <PokeCard.py> <common.py> <label>
import sys, time

pc_path, common_path, label = sys.argv[1], sys.argv[2], sys.argv[3]
pc_src = open(pc_path, 'rb').read()
cm_src = open(common_path, 'rb').read()

a = pc_src.index("def daily_get(")
b = pc_src.index("\ndef daily_reward(")
daily_get_src = pc_src[a:b]
c = cm_src.index("def detect_stage(")
d = cm_src.index("def slow_type(")
flow_src = cm_src[c:d]

IMG_STEP1 = '1780569059301.png'
IMG_STEP2 = '1780563002355.png'
IMG_STEP3 = '1780563024597.png'
IMG_DONE = '1780563047420.png'    # 已兌換
IMG_TITLE = '1780569123868.png'   # EnterShopRedeemPanel check
IMG_WRONG = '1789823221157.png'


class Pattern(object):
    def __init__(self, name):
        self.name = name
    def similar(self, v):
        return self
    def targetOffset(self, x, y):
        return self
    def __str__(self):
        return self.name


def run_scenario(cfg):
    st = {'log': [], 'back': 0, 'done_exists_calls': 0, 'outer_done_clicks': 0}

    def write_log(msg, level=None):
        st['log'].append(msg)

    class CommonStub(object):
        pass
    common = CommonStub()

    def pic_click(arg, *a, **kw):
        name = str(arg)
        if name == IMG_STEP1:
            return cfg['step1']
        if name == IMG_STEP2:
            return cfg['step2']
        if name == IMG_STEP3:
            return cfg['step3']
        if name == IMG_DONE:
            st['outer_done_clicks'] += 1
            return cfg['outer_done']
        raise Exception("unexpected pic_click " + name)

    common.pic_click = pic_click
    common.write_log = write_log
    common.CapturePic = lambda n: st['log'].append('CapturePic ' + n)

    ns = {'write_log': write_log, 'common': common, 'Pattern': Pattern, 'time': time}
    exec flow_src in ns
    common.detect_stage = ns['detect_stage']
    common.run_flow = ns['run_flow']

    class Region(object):
        def exists(self, pat, sec=0):
            name = str(pat)
            if name == IMG_TITLE:
                return True
            if name == IMG_WRONG:
                return False
            if name == IMG_DONE:
                seq = cfg['done_exists']
                i = st['done_exists_calls']
                st['done_exists_calls'] += 1
                return seq[min(i, len(seq) - 1)]
            raise Exception("unexpected exists " + name)

    def BackTitle(acc):
        st['back'] += 1
        return True

    ns2 = {'common': common, 'Pattern': Pattern, 'time': time, 'BackTitle': BackTitle, 'wait': lambda s: None}
    exec daily_get_src in ns2
    ret = ns2['daily_get']('account1', {'region': Region()})
    st['ret'] = ret
    st['has_done'] = 'daily_get done' in st['log']
    return st


T, F = True, False
SCEN = [
    ('S1', dict(step1=T, step2=T, step3=T, done_exists=[F, F], outer_done=F)),
    ('S2', dict(step1=T, step2=T, step3=F, done_exists=[F, F], outer_done=F)),
    ('S3', dict(step1=T, step2=F, step3=T, done_exists=[F, F], outer_done=F)),
    ('S4', dict(step1=T, step2=T, step3=F, done_exists=[F, F], outer_done=T)),
    ('S5', dict(step1=F, step2=T, step3=T, done_exists=[F, F], outer_done=F)),
]
# 預期：(ret, has_done, BackTitle 次數, 外層已兌換 pic_click 次數)
EXPECT = {
    'post': {'S1': (T, T, 1, 0), 'S2': (F, F, 0, 1), 'S3': (F, F, 0, 1), 'S4': (T, F, 0, 1), 'S5': (F, F, 0, 1)},
    'pre':  {'S1': (T, T, 1, 0), 'S2': (T, T, 1, 0), 'S3': (T, T, 1, 0), 'S4': (T, T, 1, 0), 'S5': (F, F, 0, 1)},
}
kind = 'post' if label == 'post' else 'pre'
bad = 0
for name, cfg in SCEN:
    st = run_scenario(cfg)
    got = (st['ret'], st['has_done'], st['back'], st['outer_done_clicks'])
    ok = (got == EXPECT[kind][name])
    if not ok:
        bad += 1
    sys.stdout.write("%s file=%s ret=%s has_done=%s BackTitle=%d outer_已兌換_pic_click=%d done_exists_calls=%d expect=%s %s\n" % (
        name, label, st['ret'], st['has_done'], st['back'], st['outer_done_clicks'], st['done_exists_calls'],
        EXPECT[kind][name], 'MATCH' if ok else 'MISMATCH'))
sys.stdout.write("RESULT %s mismatches=%d\n" % (label, bad))
