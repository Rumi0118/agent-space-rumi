# -*- coding: utf-8 -*-
import sys
f = sys.argv[1]
compile(open(f, 'rb').read(), f, 'exec')
print('COMPILE_OK')
