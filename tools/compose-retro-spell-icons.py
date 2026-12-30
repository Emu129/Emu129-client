# Assemble les icônes de sorts du client Dofus Retro 1.50.2 (fond + cadre + dessin) en un SWF par sort et par style.
# Reproduit SpellFullIcon du Retro : Color.setRGB sur _spellBackground, _spellFrame et _spellPrint.
# Usage : python3 -I tools/compose-retro-spell-icons.py <spells.json Retro> <classes.json Retro> <ids des sorts> \
#           <clips/spells/icons du Retro> <dossier de sortie>
# Les JSON viennent des lang Retro (spells_fr, classes_fr) décodées par decode_lang_swf.py.
import sys, json, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf, parse_tags, tag_bytes

class Bits:
    def __init__(s, d, pos): s.d=d; s.p=pos*8
    def u(s, n):
        v=0
        for _ in range(n):
            v=(v<<1)|((s.d[s.p>>3]>>(7-(s.p&7)))&1); s.p+=1
        return v
    def byte_pos(s): return (s.p+7)//8

def skip_rect(d, pos):
    b=Bits(d,pos); n=b.u(5); b.u(4*n)
    return b.byte_pos()

def skip_matrix(d, pos):
    b=Bits(d,pos)
    if b.u(1): n=b.u(5); b.u(n); b.u(n)
    if b.u(1): n=b.u(5); b.u(n); b.u(n)
    n=b.u(5); b.u(n); b.u(n)
    return b.byte_pos()

def skip_cxform_alpha(d, pos):
    b=Bits(d,pos); ha=b.u(1); hm=b.u(1); n=b.u(4)
    if hm: [b.u(n) for _ in range(4)]
    if ha: [b.u(n) for _ in range(4)]
    return b.byte_pos()

def cxform_set_rgb(rgb):
    # mult r,g,b = 0, a = 256 ; add r,g,b = rgb, a = 0  (same as Color.setRGB)
    r,g,bl=(rgb>>16)&255,(rgb>>8)&255,rgb&255
    vals=[0,0,0,256,r,g,bl,0]; n=10
    bits='1'+'1'+format(n,'04b')+''.join(format(v & ((1<<n)-1),'0%db'%n) for v in [vals[0],vals[1],vals[2],vals[3]]+vals[4:])
    # order in CXFORMWITHALPHA: HasAddTerms, HasMultTerms, Nbits, mult terms, add terms
    bits+= '0'*((8-len(bits)%8)%8)
    return bytes(int(bits[i:i+8],2) for i in range(0,len(bits),8))

def place2_info(d):
    flags=d[0]; depth=struct.unpack_from('<H',d,1)[0]; pos=3; cid=None
    if flags&0x02: cid=struct.unpack_from('<H',d,pos)[0]; pos+=2
    return flags,depth,cid,pos

def place2_name(d):
    flags,depth,cid,pos=place2_info(d)
    if flags&0x04: pos=skip_matrix(d,pos)
    if flags&0x08: pos=skip_cxform_alpha(d,pos)
    if flags&0x10: pos+=2
    if flags&0x20:
        e=d.index(b'\0',pos); return d[pos:e].decode('latin-1')
    return None

def place2_rewrite(d, cid_offset=0, depth_offset=0, rgb=None):
    flags,depth,cid,pos=place2_info(d)
    out=bytearray([flags]); out+=struct.pack('<H',depth+depth_offset)
    if cid is not None: out+=struct.pack('<H',cid+cid_offset)
    rest_start=pos
    if flags&0x04: pos=skip_matrix(d,pos)
    out+=d[rest_start:pos]
    if flags&0x08:
        p2=skip_cxform_alpha(d,pos)
        if rgb is None: out+=d[pos:p2]
        pos=p2
    if rgb is not None:
        out[0]|=0x08; out+=cxform_set_rgb(rgb)
    out+=d[pos:]
    return bytes(out)

def remap_sprite(d, off):
    sid=struct.unpack_from('<H',d,0)[0]; frames=d[2:4]
    inner=parse_tags(d[4:]); out=b''
    for c,t in inner:
        if c==26 and (t[0]&0x02): t=place2_rewrite(t,cid_offset=off)
        out+=tag_bytes(c,t)
    return struct.pack('<H',sid+off)+frames+out

DEFINE_SHAPES=(2,22,32,83)
def compose(back_path, up_path, colors, out_path):
    bg_rgb, fr_rgb, pr_rgb = colors
    back=read_swf(back_path); up=read_swf(up_path)
    tags=[]
    for c,t in back['tags']:
        if c in (69,77,9,0,1): continue
        if c==26:
            name=place2_name(t)
            if name=='_spellBackground': t=place2_rewrite(t,rgb=bg_rgb)
            elif name=='_spellFrame': t=place2_rewrite(t,rgb=fr_rgb)
        tags.append([c,t])
    OFF=100
    for c,t in up['tags']:
        if c in (69,77,9,0,1,56): continue
        if c in DEFINE_SHAPES:
            t=struct.pack('<H',struct.unpack_from('<H',t,0)[0]+OFF)+t[2:]
        elif c==39: t=remap_sprite(t,OFF)
        elif c==26:
            name=place2_name(t)
            t=place2_rewrite(t,cid_offset=OFF if (t[0]&2) else 0,depth_offset=100,rgb=pr_rgb if name=='_spellPrint' else None)
        elif c not in (26,):
            raise ValueError('unexpected tag %d in %s'%(c,up_path))
        tags.append([c,t])
    tags.append([1,b'']); tags.append([0,b''])
    write_swf(out_path,8,back['rect'],back['rate'],tags)

def color_index(style, spell, breeds_dark):
    if style=='remastered': return 0
    if style=='contrast': return 1
    # classic: index 3 when the spell's breed has a dark identity (classes lang "di"), else 2
    return 3 if breeds_dark.get(str(spell.get('b')),False) else 2

STYLES=('remastered','classic')

if __name__=='__main__':
    retro_spells, retro_classes, our_spell_ids, icons_dir, out_dir = sys.argv[1:6]
    S=json.load(open(retro_spells))['S']
    G=json.load(open(retro_classes))['G']
    dark={k:bool(v.get('di')) for k,v in G.items() if isinstance(v,dict)}
    ours=[l.strip() for l in open(our_spell_ids) if l.strip()]
    stats={'ok':0,'missing':[]}
    # « Contrasté » utilise les icônes d'origine du client 1.29 (EMU129-82) : pas de dossier contrast/
    for style in STYLES:
        os.makedirs(os.path.join(out_dir,style),exist_ok=True)
    for sid in ours:
        sp=S.get(sid); ip=sp.get('i') if sp else None
        up=os.path.join(icons_dir,'up','%s.swf'%ip['up']) if ip else None
        if not ip or not os.path.exists(up):
            stats['missing'].append(sid); continue
        back=os.path.join(icons_dir,'back','%s.swf'%ip['b'])
        for style in STYLES:
            i=color_index(style,sp,dark)
            compose(back,up,(ip['bc'][i],ip['fc'][i],ip['pc'][i]),os.path.join(out_dir,style,'%s.swf'%sid))
        stats['ok']+=1
    print('composed',stats['ok'],'missing',len(stats['missing']))
    print('missing:',' '.join(stats['missing']))
