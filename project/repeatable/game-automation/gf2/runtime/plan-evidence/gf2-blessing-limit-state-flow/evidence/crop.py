import sys
from javax.imageio import ImageIO
from java.io import File
src, dst, x, y, w, h = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), int(sys.argv[6])
img = ImageIO.read(File(src))
sub = img.getSubimage(x, y, w, h)
from java.awt.image import BufferedImage
out = BufferedImage(w, h, BufferedImage.TYPE_INT_RGB)
g = out.createGraphics(); g.drawImage(sub, 0, 0, None); g.dispose()
ok = ImageIO.write(out, "png", File(dst))
print "written", dst, w, h, ok
