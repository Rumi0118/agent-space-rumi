from javax.imageio import ImageIO
from java.io import File
import sys
src = ImageIO.read(File("src-215944.png"))
t = ImageIO.read(File(sys.argv[1]))
print "template size", t.getWidth(), t.getHeight()
d = 0
for y in range(t.getHeight()):
    for x in range(t.getWidth()):
        if (src.getRGB(290 + x, 962 + y) & 0xFFFFFF) != (t.getRGB(x, y) & 0xFFFFFF): d += 1
print "diff_pixels", d
