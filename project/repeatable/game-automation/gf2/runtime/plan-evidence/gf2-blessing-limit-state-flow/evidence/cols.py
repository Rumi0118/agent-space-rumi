from javax.imageio import ImageIO
from java.io import File
im = ImageIO.read(File("cand-tight.png"))
out=[]
for x in range(im.getWidth()):
    c=0
    for y in range(im.getHeight()):
        p=im.getRGB(x,y); r=(p>>16)&255; g=(p>>8)&255; b=p&255
        if (r+g+b)/3>95: c+=1
    out.append("%d:%d"%(x+290,c))
print " ".join(out)
