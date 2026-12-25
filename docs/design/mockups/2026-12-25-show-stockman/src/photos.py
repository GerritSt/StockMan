# Makes two more pictures: an invented vaccine label (with the drawing of round 28), and the cow and farm from the app's own sample photo.
import sys,re,os,tempfile
from PIL import Image
here=os.path.dirname(os.path.abspath(__file__));s=open(here+'/../../2026-12-25-photo-helper/src/photos.py').read()
a=s.index('# ---- a page from a notebook');b=s.index('# ---- a medicine label');c=s.index('# ---- a gate')
s=s[:a]+s[b:c].replace('/label.jpg','/vaccine.jpg').replace('Voorbeeld LA','Voorbeeld Vac').replace('(24,94,128)','(122,52,40)').replace('For infections in cattle.','A vaccine for cattle.').replace('Cattle: 1 ml for every 10 kg,','Cattle: 2 ml for each animal,').replace('into the muscle.','under the skin.').replace('Not for calves under 1 month.','Not for calves under 3 months.').replace('28 days','21 days').replace('VB4471','VV2093').replace('08/2027','11/2027').replace('sd.ellipse((395,992,640,1072),fill=205)','pass')
sys.argv=['x',here];exec(s)
f=Image.open(sys.argv[2] if len(sys.argv)>2 else os.environ['FARM']).convert('RGB')
f.crop((590,190,790,400)).resize((800,840),Image.LANCZOS).save(here+'/animal.jpg',quality=60,optimize=True)
f.resize((640,362),Image.LANCZOS).save(here+'/farm.jpg',quality=62,optimize=True)
for n in('page','label','gate','vaccine'):
    i=Image.open(f'{here}/{n}.jpg');i.thumbnail((560,900));i.save(f'{here}/{n}.jpg',quality=60,optimize=True)
