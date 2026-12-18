# Jython/CPython-compatible stub test. Extracts old/new fragments from files, not hand-copied.
import sys

def frag(path, a, b):
    ls = open(path).read().split('\n')
    return ls[a - 1:b]

old = frag('GF2.py.before', 655, 663)
new = frag('GF2.py', 655, 664)
assert len(old) == 9 and len(new) == 10
assert old[0].startswith(' ' * 16 + 'if (FinishBattle'), old[0]
assert new[0].startswith(' ' * 16 + 'fb_result ='), new[0]
assert old[-1].strip() == 'battle_count += 1' and new[-1].strip() == 'battle_count += 1'
assert old[0].index('i') == 16 and new[0].index('f') == 16


def build(lines):
    src = ['while True:'] + [l[12:] for l in lines]  # fragment at 8 (16-12+4)
    src.append('    _iter_done = True')
    src.append('    break')
    return '\n'.join(src) + '\n'


def run(code, result):
    calls = []
    logs = []

    class C(object):
        def savelog(self, a, b, c):
            logs.append(c)
    env = {'common': C(), 'success_count': 0, 'battle_count': 0, '_iter_done': False}

    def FinishBattle(pic):
        calls.append(pic)
        return result
    env['FinishBattle'] = FinishBattle
    exec code in env
    return len(calls), logs, env

fails = 0
for label, lines, expect_calls in (('old', old, {'Win': 1, 'Lose': 2, 'NoEnter': 3}),
                                   ('new', new, {'Win': 1, 'Lose': 1, 'NoEnter': 1})):
    code = build(lines)
    for r in ('Win', 'Lose', 'NoEnter'):
        n, logs, env = run(code, r)
        ok = (n == expect_calls[r])
        if label == 'new':
            if r == 'Win':
                ok = ok and env['success_count'] == 1 and env['battle_count'] == 1 and env['_iter_done'] and logs == ['FinishBattle success count: 1']
            elif r == 'Lose':
                ok = ok and env['battle_count'] == 1 and env['_iter_done'] and logs == ['FinishBattle Fail']
            else:
                ok = ok and env['battle_count'] == 0 and (not env['_iter_done']) and logs == ['MissionPVP battle limit reached.']
        print('%s %-7s calls=%d battle_count=%d iter_done=%s logs=%s -> %s' % (label, r, n, env['battle_count'], env['_iter_done'], logs, 'PASS' if ok else 'FAIL'))
        if not ok:
            fails += 1
print('FAILS=%d' % fails)
sys.exit(1 if fails else 0)
