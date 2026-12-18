import sys
p = sys.argv[1]
src = open(p, 'rb').read()
compile(src, p, 'exec')
print("SYNTAX_OK " + p)
