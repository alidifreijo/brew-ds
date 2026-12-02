// Brew doc builder. Stored in the file (shared plugin data brew/docLib) and loaded with new AsyncFunction.
// Usage: const B = await lib(figma); await B.build(spec)
const V = {}; // var name -> Variable
const M = {}; // collection modes
async function init() {
  for (const f of [['Inter','Regular'],['Inter','Medium'],['Inter','Semi Bold'],['JetBrains Mono','Regular'],['Noto Sans Arabic','Medium']]) {
    try { await figma.loadFontAsync({family:f[0],style:f[1]}); } catch(e) {}
  }
  for (const v of await figma.variables.getLocalVariablesAsync()) V[v.name] = v;
  for (const c of await figma.variables.getLocalVariableCollectionsAsync()) M[c.name] = c;
}
function paint(name) {
  const v = V['color/'+name] || V[name];
  const p = {type:'SOLID',color:{r:0.5,g:0.5,b:0.5}};
  return v ? figma.variables.setBoundVariableForPaint(p,'color',v) : p;
}
function fill(n,name){ n.fills = name ? [paint(name)] : []; return n; }
function stroke(n,name,w=1,sides){ n.strokes=[paint(name)]; n.strokeAlign='INSIDE';
  if (sides){ n.strokeTopWeight=sides[0]; n.strokeRightWeight=sides[1]; n.strokeBottomWeight=sides[2]; n.strokeLeftWeight=sides[3]; } else n.strokeWeight=w; return n; }
function T(str, size=14, style='Regular', color='ink-muted', o={}) {
  const t = figma.createText();
  t.fontName = {family: o.mono ? 'JetBrains Mono' : (o.ar ? 'Noto Sans Arabic' : 'Inter'), style: o.mono ? 'Regular' : style};
  t.fontSize = size; t.characters = String(str); fill(t,color); t.name = String(str).slice(0,40);
  if (o.w) { t.textAutoResize='HEIGHT'; t.resize(o.w, t.height); } else t.textAutoResize='WIDTH_AND_HEIGHT';
  if (o.lh) t.lineHeight={unit:'PIXELS',value:o.lh};
  return t;
}
function F(name, dir='V', o={}) {
  const f = figma.createFrame(); f.name=name; f.layoutMode = dir==='H'?'HORIZONTAL':'VERTICAL';
  f.primaryAxisSizingMode='AUTO'; f.counterAxisSizingMode='AUTO';
  f.itemSpacing = o.gap||0; const p=o.pad||[0,0,0,0]; [f.paddingTop,f.paddingRight,f.paddingBottom,f.paddingLeft]=typeof p==='number'?[p,p,p,p]:p;
  fill(f,o.fill||null); if (o.r) f.cornerRadius=o.r; if (o.stroke) stroke(f,o.stroke,o.sw||1,o.sides);
  f.counterAxisAlignItems = o.cross||'MIN'; f.primaryAxisAlignItems = o.main||'MIN';
  if (o.wrap) { f.layoutWrap='WRAP'; f.counterAxisSpacing=o.wrap; }
  f.clipsContent=false;
  return f;
}
function add(parent, child, sizing) { parent.appendChild(child); if (sizing) { if (sizing.includes('fillW')) child.layoutSizingHorizontal='FILL'; if (sizing.includes('fillH')) child.layoutSizingVertical='FILL'; } return child; }
function fixW(f,w){ f.resize(w,f.height); if (f.layoutMode==='VERTICAL') { f.counterAxisSizingMode='FIXED'; f.primaryAxisSizingMode='AUTO'; } else { f.primaryAxisSizingMode='FIXED'; f.counterAxisSizingMode='AUTO'; } return f; }

// ── components ────────────────────────────────────────────────────────────
const SETS = {};
async function set(id){ if(!SETS[id]) SETS[id]=await figma.getNodeByIdAsync(id); return SETS[id]; }
async function inst(ex) { // ex: {set:'5:102', props:{Variant:'Ink', Label:'Pay'}}
  const s = await set(ex.set);
  const base = s.type==='COMPONENT_SET' ? s.defaultVariant : s;
  const i = base.createInstance();
  if (ex.props && s.type==='COMPONENT_SET' || (ex.props && s.componentPropertyDefinitions)) {
    const defs = s.componentPropertyDefinitions; const out={};
    for (const [k,v] of Object.entries(ex.props||{})) {
      const key = Object.keys(defs).find(d => d===k || d.split('#')[0]===k);
      if (!key) continue;
      out[key] = defs[key].type==='BOOLEAN' ? !!v : v;
    }
    try { i.setProperties(out); } catch(e) { i.name += ' ⚠'+String(e).slice(0,40); }
  }
  if (ex.scale) i.rescale(ex.scale);
  const rb=i.absoluteRenderBounds, bb=i.absoluteBoundingBox;
  if (rb && bb && (rb.y+rb.height>bb.y+bb.height+8 || rb.x+rb.width>bb.x+bb.width+8 || rb.y<bb.y-8 || rb.x<bb.x-8)) {
    const w=figma.createFrame(); w.name='fit: '+i.name; w.fills=[]; w.clipsContent=false;
    w.resize(Math.ceil(rb.width), Math.ceil(rb.height)); w.appendChild(i); i.x=bb.x-rb.x; i.y=bb.y-rb.y; return w;
  }
  return i;
}
async function instI(ex){ const r=await inst(ex); if(r.type==='FRAME'){ const c=r.children[0]; figma.currentPage.appendChild(c); r.remove(); return c; } return r; }
function variantOptions(s){ const d=s.componentPropertyDefinitions||{}; const O=['None','Start','End']; return Object.entries(d).filter(([k,v])=>v.type==='VARIANT').map(([k,v])=>[k, v.variantOptions.every(o=>O.includes(o)) ? O.filter(o=>v.variantOptions.includes(o)) : v.variantOptions, v.defaultValue]); }

// ── layout pieces (same as the Button page) ───────────────────────────────
function section(title, w=1440) {
  const s = F('{C} · '+title,'V',{fill:'halo',r:40}); fixW(s,w);
  const h = F('header','H',{pad:[40,80,40,80],cross:'CENTER'}); add(s,h,'fillW'); add(h,T(title,32,'Semi Bold','ink'));
  const rule = figma.createRectangle(); rule.name='rule'; rule.resize(w,1); fill(rule,'hairline'); s.appendChild(rule); rule.layoutSizingHorizontal='FILL';
  space(s,32); return s;
}
function space(s,h){ const f=F('space','V'); f.resize(10,h); f.primaryAxisSizingMode='FIXED'; f.counterAxisSizingMode='FIXED'; s.appendChild(f); return f; }
function row(s, label, desc, o={}) {
  const r = F('row: '+label,'H',{gap:48,pad:[0,80,0,80]}); add(s,r,'fillW');
  const l = F('label','V',{gap:8}); fixW(l,320); add(r,l); add(l,T(label,20,'Semi Bold','ink'));
  if (desc) add(l,T(desc,14,'Regular','ink-muted',{w:320}));
  const st = F('stage','H',{fill:'surface',r:28,pad:40,gap:o.gap??32,wrap:o.wrap??(o.gap??32),cross:o.cross||'CENTER'});
  add(r,st,'fillW');
  space(s,48);
  return st;
}
async function example(parent, ex, caption) {
  const e = F('example: '+(caption||''),'V',{gap:12,cross:'CENTER'}); add(parent,e);
  const ei=await inst(ex); const ef=Math.min(1,752/ei.width,360/ei.height); if (ef<1) ei.rescale(ef); add(e, ei); if (caption) add(e,T(caption,13,'Regular','ink-muted'));
  return e;
}
function card(parent, title, text, w=408) {
  const c = F('card: '+title,'V',{fill:'halo',r:20,pad:24,gap:6}); fixW(c,w); add(parent,c);
  add(c,T(title,15,'Semi Bold','ink')); if (text) add(c,T(text,14,'Regular','ink-muted',{w:w-48}));
  return c;
}
function pill(parent, label, dot) {
  const p = F('pill: '+label,'H',{pad:[8,16,8,16],gap:8,r:999,stroke:'line-control',sw:1.5,cross:'CENTER'});
  if (dot) { const e=figma.createEllipse(); e.resize(8,8); fill(e,dot); p.appendChild(e); }
  add(p,T(label,16,'Medium','ink')); add(parent,p); return p;
}
function chip(parent, name, kind) { // token chip like Figma
  const c = F('token chip: '+name,'H',{fill:'surface',r:6,stroke:'hairline',pad:[4,8,4,8],gap:6,cross:'CENTER'});
  if (kind==='color') { const r=figma.createRectangle(); r.resize(12,12); r.cornerRadius=3; fill(r,name.replace('color/','')); stroke(r,'hairline'); c.appendChild(r); }
  else add(c,T(kind==='type'?'Aa':kind==='effect'?'◐':'#',11,'Semi Bold','ink-muted'));
  add(c,T(name,12,'Medium','ink')); add(parent,c); return c;
}
function withModes(node, brand, theme) {
  const b=M['Brand'], t=M['Theme'];
  if (b && brand) node.setExplicitVariableModeForCollection(b, b.modes.find(m=>m.name===brand).modeId);
  if (t && theme) node.setExplicitVariableModeForCollection(t, t.modes.find(m=>m.name===theme).modeId);
}

// ── token discovery from the component itself ─────────────────────────────
async function tokensOf(setIds) {
  const rows = new Map();
  const nice = n => (n.type==='COMPONENT'||n.name.includes('=')) ? 'Container' : (n.name && !/^(Frame|Rectangle|Ellipse|Vector|Group)\b/.test(n.name)) ? n.name : n.type.toLowerCase();
  async function visit(n, top) {
    const bv = n.boundVariables || {};
    const addTok = async (id, part) => { const v = await figma.variables.getVariableByIdAsync(id); if (!v) return; if (!rows.has(v.name)) rows.set(v.name,{part, v}); };
    if (bv.fills) for (const a of bv.fills) await addTok(a.id, nice(n)+' · fill');
    if (bv.strokes) for (const a of bv.strokes) await addTok(a.id, nice(n)+' · border');
    for (const k of ['topLeftRadius','cornerRadius']) if (bv[k]) await addTok(bv[k].id, nice(n)+' · radius');
    for (const k of ['paddingLeft','paddingTop']) if (bv[k]) await addTok(bv[k].id, nice(n)+' · padding');
    if (bv.itemSpacing) await addTok(bv.itemSpacing.id, nice(n)+' · gap');
    for (const k of ['minHeight','height','minWidth','width']) if (bv[k]) await addTok(bv[k].id, nice(n)+' · '+k.replace('min','min ').toLowerCase());
    if (bv.strokeWeight || bv.strokeTopWeight) await addTok((bv.strokeWeight||bv.strokeTopWeight).id, nice(n)+' · border width');
    if (n.type==='TEXT' && n.textStyleId && typeof n.textStyleId==='string') { const st=await figma.getStyleByIdAsync(n.textStyleId); if (st && !rows.has(st.name)) rows.set(st.name,{part:nice(n)+' · type', style:st}); }
    if (n.effectStyleId && typeof n.effectStyleId==='string') { const st=await figma.getStyleByIdAsync(n.effectStyleId); if (st && !rows.has(st.name)) rows.set(st.name,{part:nice(n)+' · shadow', effect:st}); }
    if ('children' in n && n.type!=='INSTANCE') for (const c of n.children) await visit(c);
  }
  for (const id of setIds) { const s=await set(id); const vs = s.type==='COMPONENT_SET'? s.children : [s]; for (const v of vs) for (const c of [v]) await visit(c); }
  return rows;
}
async function resolveFloat(v) {
  let val = Object.values(v.valuesByMode)[0];
  for (let i=0;i<5 && val && val.type==='VARIABLE_ALIAS';i++){ const a=await figma.variables.getVariableByIdAsync(val.id); val=Object.values(a.valuesByMode)[0]; }
  return typeof val==='number' ? (Math.round(val*10)/10) : val;
}
async function tokenTable(stage, setIds, extra=[]) {
  const rows = await tokensOf(setIds);
  for (const e of extra) if (!rows.has(e[1])) rows.set(e[1],{part:e[0], v:V[e[1]]});
  const t = F('tokens table','V',{fill:'halo',r:20,pad:[8,24,8,24]}); add(stage,t,'fillW');
  const W=[190,250,200,144];
  const mk = (name, sizes) => { const r=F(name,'H',{pad:[14,0,14,0],cross:'CENTER',stroke:'hairline',sides:[0,0,1,0]}); add(t,r,'fillW');
    return W.map(w=>{ const c=F('cell','H',{gap:8,cross:'CENTER'}); add(r,c); c.resize(w,24); c.primaryAxisSizingMode='FIXED'; c.counterAxisSizingMode='AUTO'; return c; }); };
  const h = mk('header row'); ['Part','Token','Light','Dark'].forEach((x,i)=>add(h[i],T(x,12,'Medium','ink-muted')));
  const sorted = [...rows.entries()].sort((a,b)=>{ const o=x=>x[0].startsWith('color/')?0:x[0].startsWith('Type')?2:x[1].effect?3:1; return o(a)-o(b); });
  for (const [name, r] of sorted.slice(0,22)) {
    const c = mk('row');
    add(c[0],T(r.part.charAt(0).toUpperCase()+r.part.slice(1),14,'Regular','ink',{w:180}));
    if (r.v && r.v.resolvedType==='COLOR') {
      chip(c[1],name,'color');
      for (const [i,theme] of [[2,'Light'],[3,'Dark']]) { const sw=F('swatch','H'); const q=figma.createRectangle(); q.resize(24,24); q.cornerRadius=7; fill(q,name.replace('color/','')); stroke(q,'hairline'); sw.appendChild(q); withModes(sw,null,theme); add(c[i],sw); }
    } else if (r.v) {
      chip(c[1],name,'num'); add(c[2],T(String(await resolveFloat(r.v)),14,'Medium','ink')); add(c[3],T('same',14,'Regular','ink-muted'));
    } else if (r.style) {
      chip(c[1],name,'type'); add(c[2],T(r.style.fontSize+' / '+(({Regular:400,Medium:500,'Semi Bold':600,Bold:700})[r.style.fontName.style]||r.style.fontName.style),14,'Medium','ink')); add(c[3],T('same',14,'Regular','ink-muted'));
    } else if (r.effect) {
      chip(c[1],name,'effect'); add(c[2],T('Light style',14,'Medium','ink')); add(c[3],T('Dark style',14,'Regular','ink-muted'));
    }
  }
  return rows.size;
}

// ── visuals for accessibility tiles ───────────────────────────────────────
async function a11yVisual(v, a) {
  if (a.kind==='reader') { const b=F('bubble','V',{gap:10,cross:'CENTER'}); add(v,b);
    const voice=F('voice','H',{fill:'obsidian',r:14,pad:[10,14,10,14],gap:8,cross:'CENTER'}); add(voice,T('🔊',13,'Regular','on-obsidian')); add(voice,T(a.say,13,'Medium','on-obsidian')); add(b,voice); add(b,await inst(a.ex)); }
  else if (a.kind==='keys') { const b=F('keys','V',{gap:12,cross:'CENTER'}); add(v,b); const k=F('caps','H',{gap:6}); add(b,k);
    for (const key of a.keys) { const c=F('key','H',{fill:'halo',r:8,stroke:'line-control',pad:[6,10,6,10]}); add(c,T(key,13,'Medium','ink')); add(k,c); }
    add(b,await inst(a.ex)); }
  else if (a.kind==='target') { const b=F('target','V',{gap:8,cross:'CENTER'}); add(v,b); const w=F('box','H',{stroke:'signal',pad:0}); w.dashPattern=[4,3]; add(w,await inst(a.ex)); add(b,w); add(b,T(a.size||'48 × 48 minimum',12,'Medium','signal')); }
  else if (a.kind==='contrast') { const b=F('ratios','H',{gap:12,cross:'CENTER'}); add(v,b);
    for (const [lab,ratio] of a.ratios) { const c=F('ratio','V',{fill:'halo',r:12,pad:[10,14,10,14],gap:2}); add(c,T(ratio,18,'Semi Bold','ink')); add(c,T(lab,12,'Regular','ink-muted')); add(b,c); } }
  else { add(v, await inst(a.ex)); }
}

// ── the build ─────────────────────────────────────────────────────────────
async function build(S) {
  await init();
  const page = figma.root.children.find(p=>p.name.replace(/^[^A-Za-z]+/,'')===S.page);
  await figma.setCurrentPageAsync(page);
  for (const n of page.children.filter(n=>n.name.startsWith(S.title+' · ')||n.name.startsWith('column heading:')||n.name.startsWith('Doc / '+S.title)||n.name.startsWith('Doc / '))) n.remove();
  const sets = S.sets; // ids
  const main = await set(sets[0]);
  const right = Math.max(...page.children.map(n=>n.x+n.width));
  const X0 = Math.max(1912, Math.ceil((right+200)/40)*40), Y0=240, GAP=120, COLW=1560;
  const cols=[[],[],[]];
  const named = s => { s.name = s.name.replace('{C}',S.title); return s; };

  // 1 · Overview
  {
    const s = named(F('{C} · Overview','V',{fill:'halo',r:40})); fixW(s,1440);
    const top=F('top bar','H',{pad:[40,80,40,80],cross:'CENTER',main:'SPACE_BETWEEN'}); add(s,top,'fillW');
    const wm=F('wordmark','H',{gap:10,cross:'CENTER'}); const sq=figma.createRectangle(); sq.resize(28,28); sq.cornerRadius=9; fill(sq,'obsidian'); wm.appendChild(sq); add(wm,T('Brew',22,'Semi Bold','ink')); add(top,wm);
    add(top,T(S.category,16,'Regular','ink-muted'));
    const cv=F('cover','V',{gap:32,pad:[96,80,96,80]}); add(s,cv,'fillW');
    add(cv,T(S.title,128,'Medium','ink')); add(cv,T(S.desc,24,'Regular','ink-muted',{w:820}));
    const chips=F('chips','H',{gap:10,cross:'CENTER'}); add(cv,chips);
    pill(chips,'Component'); pill(chips,'Built in Flutter','success-ink'); for (const w of S.widgets) pill(chips,w); pill(chips,'Widgetbook ↗');
    const meta=F('meta','H',{gap:24}); add(cv,meta);
    for (const m of ['brew_ui 0.7.0','Updated '+S.date,'Owner: Design system team','Related: '+S.related.join(' · ')]) add(meta,T(m,14,'Regular','ink-muted'));
    const when=F('when','H',{gap:16}); add(cv,when);
    for (const [h,dot,items] of [['Use it for','success-ink',S.useFor],['Use something else for','danger-ink',S.useElse]]) {
      const c=F(h,'V',{fill:'surface',r:24,pad:28,gap:10}); fixW(c,400); add(when,c);
      const hh=F('h','H',{gap:8,cross:'CENTER'}); const e=figma.createEllipse(); e.resize(10,10); fill(e,dot); hh.appendChild(e); add(hh,T(h,16,'Semi Bold','ink')); add(c,hh);
      for (const it of items) add(c,T(it,15,'Regular','ink-muted',{w:344}));
    }
    const sw=F('stage wrap','V',{pad:[0,40,0,40]}); add(s,sw,'fillW');
    const cm=F('copy me','V',{fill:'surface',r:40,pad:120,gap:24,cross:'CENTER',main:'CENTER'}); add(sw,cm,'fillW');
    add(cm, await inst({...S.copyMe, scale: S.copyMe.scale||1.6})); add(cm,T('Copy me: the default to start from.',14,'Regular','ink-muted'));
    const ft=F('footer','H',{pad:[40,0,40,0],main:'CENTER'}); add(s,ft,'fillW'); add(ft,T('Brew design system · Figma is the source of truth, Flutter follows',14,'Regular','ink-muted'));
    cols[0].push(s);
  }
  // 1 · Variants & states (auto from the component properties)
  {
    const s = named(section('Variants & states'));
    for (const g of S.groups) {
      const gs = await set(g.set);
      for (const [prop, opts, def] of variantOptions(gs)) {
        if ((g.skip||[]).includes(prop)) continue;
        const desc = (g.desc||{})[prop] || '';
        const st = row(s, (g.prefix?g.prefix+' · ':'')+prop, desc);
        for (const o of opts) await example(st, {set:g.set, props:{...(g.base||{}), [prop]:o}}, o);
      }
      for (const b of (g.booleans||[])) {
        const st = row(s, (g.prefix?g.prefix+' · ':'')+b.prop, b.desc||'');
        await example(st,{set:g.set,props:{...(g.base||{}),[b.prop]:false}},'Off'); await example(st,{set:g.set,props:{...(g.base||{}),[b.prop]:true}},'On');
      }
      if (g.only) { const st = row(s, g.prefix, g.only); await example(st,{set:g.set,props:g.base||{}}); }
    }
    const st = row(s,'Brands and themes','Same component, four looks. Only the tokens change.',{gap:16,wrap:24});
    for (const [b,t] of [['Crema','Light'],['Crema','Dark'],['Rooibos','Light'],['Rooibos','Dark']]) {
      const tile=F(b+' · '+t,'V',{fill:'canvas',r:24,pad:24,gap:16}); add(st,tile); withModes(tile,b,t);
      add(tile,T(b+' · '+t,13,'Medium','ink')); const bi=await inst(S.brandEx || S.copyMe); const bf=Math.min(1,340/bi.width,300/bi.height); if (bf<1) bi.rescale(bf); add(tile, bi);
    }
    cols[0].push(s);
  }
  // 1 · Anatomy & behaviour
  {
    const s = named(section('Anatomy & behaviour'));
    const st = row(s,'Anatomy',S.anatomy.desc||'Numbers match the layers in the component.',{gap:32,wrap:32,cross:'CENTER'});
    const sp=F('specimen','V',{pad:[40,24,40,48],cross:'CENTER'}); const placed=[]; add(st,sp);
    const specimen = await inst({...S.anatomy.ex, scale:S.anatomy.scale||1.5}); add(sp,specimen);
    const lg=F('legend','V',{fill:'halo',r:20,pad:24,gap:16}); fixW(lg,360); add(st,lg);
    let i=1;
    for (const [part,text,layer] of S.anatomy.parts) {
      const p=F('part','H',{gap:12}); add(lg,p);
      const mk=()=>{const m=F('marker '+i,'H',{fill:'signal',r:999,pad:[2,8,2,8],cross:'CENTER'}); add(m,T(String(i),12,'Semi Bold','on-obsidian')); return m;};
      add(p,mk()); const tx=F('tx','V',{gap:2}); add(p,tx); add(tx,T(part,14,'Semi Bold','ink')); add(tx,T(text,14,'Regular','ink-muted',{w:280}));
      if (layer) { const target = specimen.findOne(n=>n.name===layer); if (target) { const m=mk(); sp.appendChild(m); m.layoutPositioning='ABSOLUTE';
        const tb=target.absoluteBoundingBox, sb=sp.absoluteBoundingBox; let mx=Math.max(0,tb.x-sb.x-28), my=Math.max(0,tb.y-sb.y+Math.min(tb.height,40)/2-10); while (placed.some(p=>Math.abs(p[0]-mx)<24 && Math.abs(p[1]-my)<22)) my+=22; placed.push([mx,my]); m.x=mx; m.y=my; } }
      i++;
    }
    if (S.behaviour && S.behaviour.length) {
      const bs = row(s,'Behaviour','What each state does, and why.',{gap:12,wrap:12,cross:'MIN'});
      const demos=[]; for (const b of S.behaviour) demos.push(await inst(b[2])); const bw = (S.behaviour.length%3===0 && Math.max(...demos.map(d=>d.width))<=221) ? 269 : 410; for (const [bi,b] of S.behaviour.entries()) { const c=F('card: '+b[0],'V',{fill:'halo',r:20,pad:24,gap:8}); fixW(c,bw); add(bs,c);
        const d=F('demo','H',{pad:[8,0,8,0]}); add(c,d); const dm=demos[bi]; if (dm.width>bw-48) dm.rescale((bw-48)/dm.width); add(d, dm); add(c,T(b[0],15,'Semi Bold','ink')); add(c,T(b[1],14,'Regular','ink-muted',{w:bw-48})); }
    }
    { // text scaling: a real 200% copy (detached, fonts doubled)
      const ts = row(s,'Text scaling',S.textScaling,{gap:48,wrap:16});
      await example(ts, S.scaleEx || S.copyMe, '100%');
      const e=F('example: 200%','V',{gap:12,cross:'CENTER'}); add(ts,e);
      const big=(await instI(S.scaleEx || S.copyMe)).detachInstance(); add(e,big);
      for (const f of [big,...big.findAll(n=>n.type==='FRAME')]) { if (f.layoutMode==='VERTICAL') f.primaryAxisSizingMode='AUTO'; if (f.layoutMode==='HORIZONTAL') f.counterAxisSizingMode='AUTO'; }
      for (const t of big.findAll(n=>n.type==='TEXT')) { await figma.loadFontAsync(t.fontName); const SF=S.scaleFactor||2; t.fontSize=t.fontSize*SF; if (t.lineHeight.unit==='PIXELS') t.lineHeight={unit:'PIXELS',value:t.lineHeight.value*SF}; }
      big.name = 'at 200% (detached)';
      add(e,T(S.scaleNote||'200% · it grows, nothing clips',13,'Regular','ink-muted'));
    }
    cols[0].push(s);
  }
  // 2 · Usage & accessibility
  {
    const s = named(section('Usage & accessibility'));
    const st = row(s,'Do and don’t','Every rule in one place, each with the picture that proves it.',{gap:16,wrap:16,cross:'MIN'});
    for (const p of S.pairs) { const pr=F('pair','H',{gap:16}); add(st,pr); for (const [kind,side] of [['Do',p.do],['Don’t',p.dont]]) {
      const c=F(kind,'V',{fill:'halo',r:20,pad:16,gap:12}); fixW(c,408); add(pr,c); c.layoutSizingVertical='FILL';
      const ex=F('example','H',{fill:'surface',r:14,pad:16,gap:8,cross:'CENTER',main:'CENTER'}); add(c,ex,'fillW'); ex.minHeight=132;
      const grp=F('group','H',{gap:8,cross:'CENTER',wrap:8}); add(ex,grp); for (const it of side.items) add(grp, await inst(it));
      if (grp.width>344) { if (grp.children.length===1) grp.children[0].rescale(344/grp.children[0].width); else { grp.resize(344,grp.height); grp.primaryAxisSizingMode='FIXED'; for (const k of grp.children) if (k.width>344) k.rescale(344/k.width); } }
      const v=F('verdict','H',{gap:8,pad:[0,8,0,8],cross:'CENTER'}); add(c,v); const e=figma.createEllipse(); e.resize(10,10); fill(e,kind==='Do'?'success-ink':'danger-ink'); v.appendChild(e); add(v,T(kind,14,'Semi Bold','ink'));
      const cap=F('caption','V',{pad:[0,8,0,8]}); add(c,cap); add(cap,T(side.text,14,'Regular','ink-muted',{w:360}));
      const end=F('end','V'); end.resize(10,4); add(c,end);
    } }
    const as = row(s,'Accessibility','WCAG 2.2 AA. Each tile is a test in code.',{gap:16,wrap:16,cross:'MIN'});
    for (const a of S.a11y) {
      const c=F('a11y: '+a.title,'V',{fill:'halo',r:20,pad:16,gap:12}); fixW(c,408); add(as,c);
      const v=F('visual','H',{fill:'surface',r:14,pad:20,gap:12,cross:'CENTER',main:'CENTER'}); add(c,v,'fillW'); v.minHeight=150;
      await a11yVisual(v,a); for (const k of v.children) { const f=Math.min(336/k.width, 220/k.height); if (f<1) k.rescale(f); }
      const tx=F('text','V',{gap:4,pad:[0,8,0,8]}); add(c,tx); add(tx,T(a.title,14,'Semi Bold','ink')); add(tx,T(a.text,14,'Regular','ink-muted',{w:360}));
      const end=F('end','V'); end.resize(10,4); add(c,end);
    }
    if (S.rtl) {
      const rs = row(s,'RTL',S.rtl.desc,{gap:64,wrap:64});
      const l=F('LTR','V',{gap:12,cross:'CENTER'}); add(rs,l); const li=await inst(S.rtl.ex); if (li.width>340) li.rescale(340/li.width); add(l,li); add(l,T(S.rtl.ltrNote||'English · start is on the left',13,'Regular','ink-muted'));
      const r=F('RTL','V',{gap:12,cross:'CENTER'}); add(rs,r);
      const m=(await instI(S.rtl.ex)).detachInstance(); m.name='RTL mock (detached)'; add(r,m); const rf=m.width>340?340/m.width:1;
      const mirror = n => { if (n.type==='TEXT') n.textAlignHorizontal='RIGHT'; if (n.layoutMode==='HORIZONTAL') { const k=[...n.children].reverse(); k.forEach(c=>n.appendChild(c)); if (n.primaryAxisAlignItems==='MIN') n.primaryAxisAlignItems='MAX'; } if (n.layoutMode==='VERTICAL' && n.counterAxisAlignItems==='MIN') n.counterAxisAlignItems='MAX'; if ('children' in n) n.children.forEach(c=>{ if (c.type!=='INSTANCE') mirror(c); }); };
      mirror(m); for (const ic of m.findAll(n=>n.type==='INSTANCE')) { const mc=await ic.getMainComponentAsync(); if (/arrow|chevron/i.test(mc?mc.name:'')) ic.rotation=180; }
      const lt = m.findAll(n=>n.type==='TEXT');
      for (const [idx,ar] of (S.rtl.ar||[]).entries()) if (lt[idx]) { lt[idx].fontName={family:'Noto Sans Arabic',style:'Medium'}; lt[idx].characters=ar; }
      if (rf<1) m.rescale(rf); add(r,T('Arabic · start is on the right',13,'Regular','ink-muted'));
    }
    const ps = row(s,'Platforms','Same component; each platform keeps its own feel.',{gap:12,wrap:12,cross:'MIN'});
    const tb=F('platforms table','V',{fill:'halo',r:20,pad:[8,24,8,24]}); add(ps,tb,'fillW');
    for (const [p,txt] of [['iOS',S.platforms.ios],['Android',S.platforms.android],['Web',S.platforms.web]]) {
      if (!txt) continue; const r=F('row','H',{gap:24,pad:[14,0,14,0],cross:'MIN',stroke:'hairline',sides:[0,0,1,0]}); add(tb,r,'fillW');
      const c=F('c','H'); fixW(c,140); add(r,c); add(c,T(p,14,'Semi Bold','ink')); add(r,T(txt,14,'Regular','ink-muted',{w:600}));
    }
    cols[1].push(s);
  }
  // 3 · Handoff
  {
    const s = named(section('Handoff'));
    const ts = row(s,'Tokens','Read from the component itself: every variable and style it uses.',{gap:12,wrap:12,cross:'MIN'});
    await tokenTable(ts, S.sets, S.extraTokens||[]);
    const ms = row(s,'Figma → Flutter','Each Figma property becomes one parameter. Same names, same defaults.',{gap:8,wrap:8,cross:'MIN'});
    const ml=F('map','V',{gap:8}); add(ms,ml,'fillW');
    for (const [prop,opts,code] of S.map) {
      const r=F('map: '+prop,'H',{fill:'halo',r:16,pad:[16,24,16,24],gap:16,cross:'CENTER'}); add(ml,r,'fillW');
      const f=F('figma','V',{gap:2}); fixW(f,300); add(r,f); add(f,T(prop,15,'Semi Bold','ink')); if (opts) add(f,T(opts,13,'Regular','ink-muted',{w:300}));
      add(r,T('→',18,'Regular','signal')); add(r,T(code,14,'Regular','ink',{mono:true,w:400}));
    }
    for (const [label,desc,items] of [['Edge cases','What happens at the limits.',S.edge],['In code','Behaviour Flutter gives you, and what to wire.',S.inCode]]) {
      const es=row(s,label,desc,{gap:12,wrap:12,cross:'MIN'}); for (const [t,x] of items) card(es,t,x);
    }
    const cs=row(s,'Code','Copy, paste, rename.',{gap:16,wrap:16,cross:'MIN'});
    const code=F('code','V',{fill:'obsidian',r:20,pad:32}); add(cs,code,'fillW'); add(code,T("import 'package:brew_ui/brew_ui.dart';\n\n"+S.code,14,'Regular','on-obsidian',{mono:true,w:768}));
    const ls=row(s,'Tests and links','Where to see it live and where it is checked.',{gap:12,wrap:12});
    for (const l of S.links) pill(ls,l);
    cols[2].push(s);
  }
  // place columns + headings
  const heads=[['1 · What it is','Overview, variants and states, anatomy'],['2 · How to use it','Do and don’t, accessibility, RTL, platforms'],['3 · How to build it','Tokens, Figma → Flutter, edge cases, code']];
  cols.forEach((col,ci)=>{ let y=Y0; const x=X0+ci*COLW;
    const h=F('column heading: '+heads[ci][0],'V',{gap:6}); page.appendChild(h); add(h,T(heads[ci][0],40,'Semi Bold','ink')); add(h,T(heads[ci][1],20,'Regular','ink-muted')); h.x=x; h.y=100;
    for (const s of col) { page.appendChild(s); s.x=x; s.y=y; s.clipsContent=true; y+=s.height+GAP; } });
  // overflow check: unclip anything that would cut content
  const fixed=[];
  for (const col of cols) for (const s of col) for (const n of s.findAll(n=>n.type==='FRAME')) {
    if (!n.layoutMode || n.layoutMode==='NONE') continue;
    const pb=n.absoluteBoundingBox; for (const c of n.children) { const cb=c.absoluteRenderBounds; if (cb && (cb.x+cb.width>pb.x+pb.width+0.5 || cb.y+cb.height>pb.y+pb.height+0.5)) { fixed.push(n.name+'>'+c.name); break; } } }
  return {page:page.name, x:X0, sections:cols.flat().map(s=>[s.id,s.name,Math.round(s.height)]), overflow:fixed.slice(0,20)};
}
return { build, init, inst, V };
