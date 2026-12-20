# Remet nos versions de quelques décors animés (prévus pour 20 images/s) dans un SWF de décors du Retro.
# Travaille sur l'export XML de FFDec (-swf2xml / -xml2swf). Usage : transplant-decor-symbols.py <notre.xml> <retro.xml> <sortie.xml> <nom export>...
import sys, copy
import xml.etree.ElementTree as ET
DEF_ATTRS=('shapeId','spriteId','characterID','buttonId','fontId','characterId')
REF_ATTRS=('characterId','bitmapId','fontId','characterID')
def top_items(root):
    tags=root.find('tags'); return tags, list(tags)
def def_id(it):
    if it.get('type','').startswith('PlaceObject'): return None
    for a in DEF_ATTRS:
        if it.get(a) is not None: return (a,int(it.get(a)))
    return None
def refs(it):
    own=def_id(it); out=[]
    for el in it.iter():
        for a in REF_ATTRS:
            v=el.get(a)
            if v is None: continue
            if el is it and own and own[0]==a: continue
            v=int(v)
            if v not in (0,65535): out.append((el,a,v))
    return out
def exports(items):
    m={}
    for it in items:
        if it.get('type')=='ExportAssetsTag':
            ids=[e for e in it.find('tags')]; names=[e for e in it.find('names')]
            for i,n in zip(ids,names): m[n.text]=(it,i)
    return m
our_xml,retro_xml,out_xml=sys.argv[1:4]; targets=sys.argv[4:]
ot=ET.parse(our_xml); rt=ET.parse(retro_xml)
_,oitems=top_items(ot.getroot()); rtags,ritems=top_items(rt.getroot())
odefs={def_id(it)[1]:it for it in oitems if def_id(it)}
rmax=max(def_id(it)[1] for it in ritems if def_id(it))
oexp=exports(oitems); rexp=exports(ritems)
mapping={}; nxt=rmax+1; done=0
for name in targets:
    if name not in oexp or name not in rexp: print('skip',name); continue
    root_id=int(oexp[name][1].text)
    order=[]; seen=set()
    def visit(cid):
        if cid in seen or cid not in odefs: return
        seen.add(cid)
        for _,_,v in refs(odefs[cid]): visit(v)
        order.append(cid)
    visit(root_id)
    rit,rid=rexp[name]; pos=list(rtags).index(rit)
    for cid in order:
        if cid in mapping: continue
        mapping[cid]=nxt; nxt+=1
        el=copy.deepcopy(odefs[cid]); a,_=def_id(el); el.set(a,str(mapping[cid]))
        for sub,ra,v in refs(el): sub.set(ra,str(mapping.get(v,v)))
        rtags.insert(pos,el); pos+=1
    rid.text=str(mapping[root_id]); done+=1
assert nxt<65535
rt.write(out_xml,encoding='UTF-8',xml_declaration=True)
print('replaced',done,'new chars',len(mapping),'max id',nxt-1)
