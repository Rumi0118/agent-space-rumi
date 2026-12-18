# -*- coding: utf-8 -*-
import sys, io
p = sys.argv[1]
for ln in io.open(p, 'r', encoding='utf-8'):
    if u'pokecard-friendclick-check-region-scope\uff08' in ln:
        s = ln.rstrip().split(u'\uff09\uff1a', 1)[1]
        print("SUMMARY_CHARS %d : %s" % (len(s), s.encode('utf-8')))
