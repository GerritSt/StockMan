# Draws two pages with more than one kind of news on them. Needs the round 28 script for the paper and the light, and a handwriting font.
import sys,os
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
here=os.path.dirname(os.path.abspath(__file__));FONT=sys.argv[1]
s=open(here+'/../../2026-12-25-photo-helper/src/photos.py').read();a=s.index('# ---- a page from a notebook')
sys.argv=['x',here];exec(s[:a]);hand=lambda z:ImageFont.truetype(FONT,z)
def page(name,lines,ang,kind,head=None):
    p=Image.new('RGB',(W,H),(0,0,0));m=Image.new('L',(W,H),0);d=ImageDraw.Draw(p);box=(24,20,W-20,H-18);d.rectangle(box,fill=(247,244,232) if not head else (250,250,247));ImageDraw.Draw(m).rectangle(box,fill=255)
    if head:
        d.text((66,92),head[0],font=sans(38,1),fill=(40,60,50),anchor='lm');d.text((66,138),head[1],font=sans(23),fill=(90,100,92),anchor='lm');d.line((66,172,W-66,172),fill=(120,135,125),width=2)
    else:
        for i in range(13):d.line((24,110+i*90,W-20,110+i*90),fill=(180,199,214),width=2)
        d.line((98,20,98,H-18),fill=(222,150,140),width=2)
    for x,y,t,z in lines:
        for ch in t:
            f=hand(z+int(rng.integers(-2,3)));d.text((x,y+int(rng.integers(-3,4))),ch,font=f,fill=(32,40,96) if not head else (30,30,34),anchor='ls');x+=d.textlength(ch,font=f)+1
    i=place(p,m,ang,kind,300,420);i.thumbnail((560,900));i.save(f'{here}/{name}.jpg',quality=62,optimize=True)
page('notes',[(120,104,'20 Des 2026',56),(120,194,'0021 - 371 kg',58),(120,284,'0017 - 431 kg',58),(120,374,'0019 - 433 kg',58),(120,464,'0034 - 430 kg',58),(120,644,'17 mank, links agter',56),(120,824,'Dip weer 14 Jan',56),(120,1004,'Bel Piet oor hooi',56)],-1.4,'wood')
page('vet',[(66,250,'14 Dec 2026',46),(66,350,'0011  pregnant, 5 months',46),(66,430,'0014  pregnant, 4 months',46),(66,510,'0017  empty',46),(66,660,'0019  foot, Voorbeeld LA 40 ml',46),(66,740,'no slaughter 28 days',46),(66,900,'Come back in 3 weeks',46)],1,'stone',('Dr. Voorbeeld','Animal clinic, invented'))
f=Image.open(os.environ['FARM']).convert('RGB')
f.crop((250,190,560,464)).resize((930,822),Image.LANCZOS).save(here+'/herd.jpg',quality=62,optimize=True)
f.crop((560,120,820,464)).resize((780,1032),Image.LANCZOS).save(here+'/cow.jpg',quality=62,optimize=True)
