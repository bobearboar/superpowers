from PIL import Image
import sys
L = [
"........KKKK","......KKHHHH",".....KHHKKKK","....KHKPPPPP","....KHKPPPPP","...KKKPPPPPP",
"..KhhKPPPPPP","..KhhKPPPSSS","..KhhKPSSSSS","..KhhKSSKWSS","..KhhKSSKKSS","...KKKSSSSSS",
"......KSSSSS",".......KSSSS","........KKss","....KKJJJJWW","...KJJJJJJWW","..KJJKJJJJWW",
"..KJJKJJJJWW","..KJJKJJJJWW","..KJJKJJJJWW","..KJJKJJJJWW","..KSSKJJJJJJ","..KSSKKKKKKK",
"...KKKBBBBBB",".....KBBBBBB",".....KBBBBbK",".....KBBBBbK",".....KBBBBbK",".....KBBBBbK",
".....KBBBBbK","....KKWWWWWK","....KWWWWWWK","....KRRRRRRK",".....KKKKKKK"]
g=[list(r+r[::-1]) for r in L]
def s(r,c,v): g[r][c]=v
for r,c in [(3,9),(3,10),(4,10),(4,11),(5,11),(5,12),(6,12),(6,13),(7,13)]: s(r,c,'T')
s(12,11,'K');s(12,12,'K');s(13,11,'r');s(13,12,'r')
s(11,7,'r');s(11,16,'r')
for r,c in [(17,8),(18,8),(19,7),(19,8),(17,9)]: s(r,c,'Y')
for r,c in [(19,20),(18,20),(17,21),(16,21),(15,22),(14,22),(13,23)]: s(r,c,'N')
body={20:".KKKK.",21:"KGGGGK",22:"KGKKGK",23:"KGGGGK",24:".KGGK.",25:"..KK.."}
for r,row in body.items():
  for i,v in enumerate(row):
    if v!='.': s(r,18+i,v)
P={'K':(26,20,38),'H':(60,60,78),'h':(255,63,164),'P':(140,70,240),'T':(46,230,214),'S':(246,200,160),
's':(214,160,120),'W':(250,250,255),'J':(36,48,90),'Y':(255,210,63),'B':(60,90,166),'b':(42,63,120),
'R':(255,63,164),'r':(255,150,170),'G':(230,57,70),'N':(139,90,43)}
h,w=len(g),24
im=Image.new('RGBA',(w,h),(0,0,0,0))
for y,row in enumerate(g):
  assert len(row)==24,(y,len(row))
  for x,v in enumerate(row):
    if v!='.': im.putpixel((x,y),P[v]+(255,))
out=sys.argv[1]
im.save(out+'/muzisyen_24x35.png')
im.resize((w*12,h*12),Image.NEAREST).save(out+'/muzisyen_buyuk.png')
# 2-frame idle bounce (head+torso down 1px, feet fixed)
f2=Image.new('RGBA',(w,h),(0,0,0,0))
top=im.crop((0,0,w,26)); f2.paste(top,(0,1)); f2.paste(im.crop((0,27,w,h)),(0,27))
sheet=Image.new('RGBA',(w*2,h),(0,0,0,0)); sheet.paste(im,(0,0)); sheet.paste(f2,(w,0)); sheet.save(out+'/muzisyen_idle_sheet.png')
fr=[x.resize((w*10,h*10),Image.NEAREST) for x in (im,f2)]
bg=[Image.new('RGBA',fr[0].size,(30,24,50,255)) for _ in fr]
for b,f in zip(bg,fr): b.alpha_composite(f)
bg[0].save(out+'/muzisyen_idle.gif',save_all=True,append_images=bg[1:],duration=300,loop=0)
