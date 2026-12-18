import sys
from javax.imageio import ImageIO
from java.io import File
from java.awt import Color
from java.awt.image import BufferedImage
src, dst = sys.argv[1], sys.argv[2]
X0, Y0, W, H, S = 1340, 230, 140, 130, 4
img = ImageIO.read(File(src))
out = BufferedImage(W * S, H * S, BufferedImage.TYPE_INT_RGB)
g = out.createGraphics()
g.drawImage(img.getSubimage(X0, Y0, W, H).getScaledInstance(W * S, H * S, 1), 0, 0, None)
g.setColor(Color.RED)
lx, ly = (1432 - X0) * S, (324 - Y0) * S
g.drawLine(lx - 12, ly, lx + 12, ly); g.drawLine(lx, ly - 12, lx, ly + 12)
g.setColor(Color.GREEN)
g.drawRect((1373 - X0) * S, (247 - Y0) * S, (1403 - 1373) * S, (278 - 247) * S)   # dialog X glyph bbox
g.setColor(Color.YELLOW)
g.drawRect((1416 - X0) * S, (308 - Y0) * S, (1447 - 1416) * S, (339 - 308) * S)   # popup X glyph bbox
g.dispose()
ImageIO.write(out, "png", File(dst))
print "ok"
