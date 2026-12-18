# make synthetic negatives N1/N2 (fixed block R = x290..306, y962..995) and count diff pixels
from javax.imageio import ImageIO
from java.io import File
from java.awt.image import BufferedImage
src = ImageIO.read(File("src-215944.png"))
W, H = src.getWidth(), src.getHeight()
def clone():
    im = BufferedImage(W, H, BufferedImage.TYPE_INT_RGB)
    for y in range(H):
        for x in range(W):
            im.setRGB(x, y, src.getRGB(x, y) & 0xFFFFFF)
    return im
X0, X1, Y0, Y1 = 290, 306, 962, 995
n1 = clone(); n2 = clone()
for y in range(Y0, Y1 + 1):
    base = src.getRGB(X0, y)
    for x in range(X0, X1 + 1):
        n1.setRGB(x, y, base)
        n2.setRGB(x, y, src.getRGB(X0 + (X1 - x), y))
ImageIO.write(n1, "png", File("synth-N1.png"))
ImageIO.write(n2, "png", File("synth-N2.png"))
for name, im in (("N1", n1), ("N2", n2)):
    diff = 0; outside = 0
    for y in range(H):
        for x in range(W):
            if (src.getRGB(x, y) & 0xFFFFFF) != (im.getRGB(x, y) & 0xFFFFFF):
                diff += 1
                if not (X0 <= x <= X1 and Y0 <= y <= Y1): outside += 1
    print name, "diff_pixels=%d outside_R=%d" % (diff, outside)
