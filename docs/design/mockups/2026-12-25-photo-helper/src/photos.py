# Draws the three invented photos and writes where every line stands on them, in percent.
import json,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
OUT=sys.argv[1];FD=sys.argv[2] if len(sys.argv)>2 else './'  # the folder with kalam.ttf
W,H=780,1240;rng=np.random.default_rng(7)
hand=lambda s:ImageFont.truetype(FD+'kalam.ttf',s)
def sans(s,b=0):
    return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans'+('-Bold' if b else '')+'.ttf',s)
def ground(kind):
    y=np.arange(H)[:,None];x=np.arange(W)[None,:]
    if kind=='wood':
        g=np.sin(y/9+np.sin(x/160)*1.6)*8+rng.normal(0,5,(H,W));c=np.array([112,82,56])
    else:
        n=Image.fromarray((rng.random((H//24+2,W//24+2))*255).astype('uint8')).resize((W,H),3);g=(np.array(n)-128)/7+rng.normal(0,6,(H,W));c=np.array([128,124,116])
    return Image.fromarray(np.clip(c+g[...,None],0,255).astype('uint8'))
def light(im,cx,cy,dark=.42):
    y,x=np.mgrid[0:H,0:W];d=np.hypot((x-cx)/W,(y-cy)/H);m=1.04-np.clip(d-.25,0,1)*dark
    a=np.array(im).astype(float)*m[...,None]+rng.normal(0,2.2,(H,W,1));return Image.fromarray(np.clip(a,0,255).astype('uint8'))
def place(paper,mask,ang,kind,cx,cy):
    r=paper.rotate(ang,Image.BICUBIC);m=mask.rotate(ang,Image.BICUBIC);g=ground(kind)
    g.paste((25,20,15),(8,14),m.filter(ImageFilter.GaussianBlur(12)).point(lambda v:int(v*.55)));g.paste(r,(0,0),m);return light(g,cx,cy).filter(ImageFilter.GaussianBlur(.5))
def pt(x,y,ang):
    t=np.deg2rad(-ang);dx,dy=x-W/2,y-H/2;return [round((W/2+dx*np.cos(t)-dy*np.sin(t))/W*100,2),round((H/2+dx*np.sin(t)+dy*np.cos(t))/H*100,2)]
pos={}
# ---- a page from a notebook
ROWS=[('0011','405'),('0014','448'),('17','318'),('0017','431'),('0019','433'),('0021','371'),('0027','391'),('0034','43'),('0061','356'),('0104','302'),('0105','338'),('0106','269')]
p=Image.new('RGB',(W,H),(0,0,0));m=Image.new('L',(W,H),0);d=ImageDraw.Draw(p)
box=(26,22,W-22,H-20);d.rectangle(box,fill=(247,243,228));ImageDraw.Draw(m).rectangle(box,fill=255)
for i in range(14):d.line((26,110+i*84,W-22,110+i*84),fill=(178,198,214),width=2)
d.line((104,22,104,H-20),fill=(222,150,140),width=2)
ink=(32,44,104)
def write(x,y,t,s,c=ink):
    for ch in t:
        f=hand(s+int(rng.integers(-2,3)));d.text((x,y+int(rng.integers(-3,4))),ch,font=f,fill=c,anchor='ls');x+=d.textlength(ch,font=f)+1
    return x
write(126,104,'Geweeg 20 Des 2026',54);pos['day']=pt(300,84,-1.1)
for i,(t,k) in enumerate(ROWS):
    y=188+i*84;write(126,y,t,58);d.line((262,y-18,288,y-19),fill=ink,width=3);x=write(312,y,k,58);write(x+12,y,'kg',44)
    pos[t]=pt(300,y-20,-1.1)
y=188+6*84
s=Image.new('L',(W,H),0);sd=ImageDraw.Draw(s)
for _ in range(26):
    a,b=330+rng.integers(-4,96),y-22+rng.integers(-16,18);r=rng.integers(12,24);sd.ellipse((a-r,b-r*.7,a+r,b+r*.7),fill=235)
p.paste((98,74,52),(0,0),s.filter(ImageFilter.GaussianBlur(4)))
place(p,m,-1.1,'wood',300,420).save(OUT+'/page.jpg',quality=62,optimize=True)
# ---- a medicine label, on its bottle
p=Image.new('RGB',(W,H),(0,0,0));m=Image.new('L',(W,H),0);d=ImageDraw.Draw(p)
b=(36,-60,W-36,H+60);d.rounded_rectangle(b,60,fill=(104,60,28));ImageDraw.Draw(m).rounded_rectangle(b,60,fill=255)
d.rectangle((36,70,W-36,H-60),fill=(246,246,242));d.rectangle((36,70,W-36,236),fill=(24,94,128))
d.text((74,154),'Voorbeeld LA',font=sans(64,1),fill='white',anchor='lm');d.text((W-66,208),'100 ml',font=sans(26),fill='white',anchor='rm')
L=[('use','For animal use only',['For infections in cattle.']),('dose','DOSAGE',['Cattle: 1 ml for every 10 kg,','into the muscle.']),('young','',['Not for calves under 1 month.']),('days','WITHDRAWAL PERIOD',['Do not slaughter within 28 days','after the last treatment.'])]
y=290;pos2={'name':pt(360,154,1.3)}
for k,h,ls in L:
    if h:d.text((74,y),h,font=sans(26,1),fill=(20,20,20));y+=40
    pos2[k]=pt(380,y+18+(18 if len(ls)>1 else 0),1.3)
    for l in ls:d.text((74,y),l,font=sans(31),fill=(30,30,30));y+=44
    y+=74
d.text((74,y-20),'Shake before use. Keep out of the sun.',font=sans(24),fill=(60,60,60));d.text((74,y+16),'Invented. Not a medicine.',font=sans(24),fill=(60,60,60))
d.text((300,1010),'LOT  VB4471',font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',38),fill=(50,50,50));pos2['batch']=pt(400,1030,1.3)
d.text((300,1100),'EXP  08/2027',font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',38),fill=(50,50,50));pos2['exp']=pt(400,1120,1.3)
s=Image.new('L',(W,H),0);sd=ImageDraw.Draw(s);sd.ellipse((395,992,640,1072),fill=205);p.paste((255,255,255),(0,0),s.filter(ImageFilter.GaussianBlur(14)))
place(p,m,1.3,'stone',380,420).save(OUT+'/label.jpg',quality=64,optimize=True)
# ---- a gate, which belongs nowhere
g=Image.new('RGB',(W,H));d=ImageDraw.Draw(g)
for y in range(H):
    f=y/560;d.line((0,y,W,y),fill=(int(110+90*min(f,1)),int(160+50*min(f,1)),int(205+20*min(f,1))) if y<560 else (150-(y-560)//12,136-(y-560)//14,72-(y-560)//24))
for x in (90,690):d.rectangle((x-16,380,x+16,960),fill=(84,62,44))
for i in range(6):d.line((90,470+i*76,690,474+i*76),fill=(168,172,170),width=11)
d.line((90,850,690,474),fill=(168,172,170),width=11)
light(g,380,400,.3).filter(ImageFilter.GaussianBlur(.8)).save(OUT+'/gate.jpg',quality=55,optimize=True)
json.dump({'page':pos,'label':pos2},open(OUT+'/pos.json','w'));print(json.dumps({'page':pos,'label':pos2}))
