import sys
src = open(sys.argv[1]).read()
try:
    compile(src, sys.argv[1], 'exec'); print("COMPILE OK")
except SyntaxError as e:
    print("COMPILE FAIL: %s" % e)
