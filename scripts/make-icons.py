# Greyscale copy of Adwaita's full-color icons, everything else inherited
import glob, os, re, sys
src='/usr/share/icons/Adwaita/scalable'
if not os.path.isdir(src): sys.exit('Adwaita icons not found, skipping the grey icon theme')
dst=os.path.join(os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share'),'icons/Amoled')
def grey(r,g,b):
    y=0.2126*r+0.7152*g+0.0722*b
    return max(0,min(255,round(y*0.92)))
def hx(m):
    h=m[1]; h=''.join(c*2 for c in h) if len(h)==3 else h
    v=grey(*(int(h[i:i+2],16) for i in (0,2,4))); return '#%02x%02x%02x'%(v,v,v)
def rg(m):
    p=lambda s: float(s[:-1])*2.55 if s.endswith('%') else float(s)
    v=grey(*(p(m[i]) for i in (1,2,3))); return f'rgb({v},{v},{v})'
def rga(m): return rg(m).replace('rgb(','rgba(')[:-1]+','+m[4]+')'
n=0; dirs=[]
for d in sorted(os.listdir(src)):
    os.makedirs(f'{dst}/scalable/{d}',exist_ok=True); dirs.append(f'scalable/{d}')
    for f in glob.glob(f'{src}/{d}/*.svg'):
        o=f'{dst}/scalable/{d}/'+os.path.basename(f)
        if os.path.lexists(o): os.remove(o)
        if os.path.islink(f): os.symlink(os.readlink(f),o); continue
        s=open(f).read(); N=r'\s*([\d.]+%?)\s*'
        s=re.sub(r'#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})\b(?=["\';\s])',hx,s)
        s=re.sub(rf'rgb\({N},{N},{N}\)',rg,s); s=re.sub(rf'rgba\({N},{N},{N},{N}\)',rga,s); open(o,'w').write(s); n+=1
open(dst+'/index.theme','w').write('[Icon Theme]\nName=Amoled\nComment=Greyscale Adwaita, made for the AMOLED desktop theme\nInherits=Adwaita,AdwaitaLegacy,hicolor\nDirectories='+','.join(dirs)+'\n\n'+'\n'.join(f'[{d}]\nContext={d.split("/")[1].capitalize()}\nSize=128\nMinSize=8\nMaxSize=512\nType=Scalable\n' for d in dirs))
print(n,'icons')
