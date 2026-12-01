"""Tiny DTCG resolver: merges the files the resolver lists for one set of inputs and resolves every {alias}."""
import json, itertools, sys, re
import os; os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../design-system/tokens/brew')); RES=json.load(open('brew.resolver.json'))
def load(p): return json.load(open(p))
def merge(a,b):
    for k,v in b.items():
        if isinstance(v,dict) and '$value' not in v and isinstance(a.get(k),dict): merge(a[k],v)
        else: a[k]=v
    return a
def flatten(t,pre=''):
    out={}
    for k,v in t.items():
        if k.startswith('$'): continue
        p=f'{pre}.{k}' if pre else k
        if isinstance(v,dict) and '$value' in v: out[p]=v
        elif isinstance(v,dict): out.update(flatten(v,p))
    return out
def build(inputs):
    tree={}
    for item in RES['resolutionOrder']:
        kind,name=item['$ref'].split('/')[1:]
        srcs=RES['sets'][name]['sources'] if kind=='sets' else RES['modifiers'][name]['contexts'][inputs.get(name,RES['modifiers'][name]['default'])]
        for s in srcs: merge(tree,load(s['$ref']))
    flat=flatten(tree)
    def val(x,seen=()):
        if isinstance(x,str) and re.fullmatch(r'\{[^}]+\}',x):
            key=x[1:-1]
            if key in seen or key not in flat: raise KeyError(f'unresolved {x}')
            return val(flat[key]['$value'],seen+(key,))
        if isinstance(x,dict): return {k:val(v,seen) for k,v in x.items()}
        if isinstance(x,list): return [val(v,seen) for v in x]
        return x
    return {k:{'type':v.get('$type'),'value':val(v['$value'])} for k,v in flat.items()}
if __name__=='__main__':
    mods=RES['modifiers']; combos=list(itertools.product(*[list(m['contexts']) for m in mods.values()]))
    for c in combos: build(dict(zip(mods,c)))
    print(f'OK: {len(combos)} combinations resolve with no broken references')
