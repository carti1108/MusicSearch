// MusicSearch DS Builder — Figma development plugin.
// Rebuilds the design-system draft in the "MusicSearch Design System" file so it
// matches the shipped iOS app: adds missing variables and text styles (never
// changes existing variable values), then regenerates the Tokens specimen and the
// Components / Screens pages. Run it from the Figma desktop app.

const LOG = [];
const step = async (name, fn) => {
  try {
    return await fn();
  } catch (error) {
    LOG.push(`${name}: ${error && error.message ? error.message : error}`);
    return null;
  }
};

// ---------- variables ----------

const PRIMITIVE_ADDITIONS = [
  ['color/cyan/300', '#7DDEF5'],
  ['color/white-alpha/a60', '#FFFFFF99'],
  ['color/weather/clear-top', '#3399E6'], ['color/weather/clear-bottom', '#1A66CC'],
  ['color/weather/clouds-top', '#667380'], ['color/weather/clouds-bottom', '#33404D'],
  ['color/weather/rain-top', '#334D66'], ['color/weather/rain-bottom', '#1A2633'],
  ['color/weather/thunderstorm-top', '#331A4D'], ['color/weather/thunderstorm-bottom', '#0D0D1A'],
  ['color/weather/snow-top', '#8099B3'], ['color/weather/snow-bottom', '#4D6680'],
];
const WEATHER = ['clear', 'clouds', 'rain', 'thunderstorm', 'snow'];
// Removed by decision (2026-10-24): rank colors are not used by the shipped app.
const REMOVED_VARIABLES = [
  ['semantic', 'color/rank/first'], ['semantic', 'color/rank/second'], ['semantic', 'color/rank/third'], ['semantic', 'color/rank/other'],
  ['primitive', 'color/yellow/500'], ['primitive', 'color/orange/500'],
];
const SEMANTIC_COLOR_ADDITIONS = [
  ['color/accent/tint', 'color/cyan/300', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL', 'STROKE_COLOR']],
  ['color/tabBar/selected', 'color/cyan/300', ['TEXT_FILL', 'SHAPE_FILL']],
  ['color/tabBar/normal', 'color/white-alpha/a60', ['TEXT_FILL', 'SHAPE_FILL']],
  ...WEATHER.flatMap((w) => [
    [`color/weather/${w}/top`, `color/weather/${w}-top`, ['FRAME_FILL', 'SHAPE_FILL']],
    [`color/weather/${w}/bottom`, `color/weather/${w}-bottom`, ['FRAME_FILL', 'SHAPE_FILL']],
  ]),
];
// style → [size, lineHeight, weight, letterSpacing]
const TYPOGRAPHY_ADDITIONS = {
  'display/xl': [62, 64, 800, -2.48],
  'rank/lg': [54, 56, 900, 0],
  'rank/md': [42, 44, 900, 0],
};
const INTER_STYLE = { 400: 'Regular', 500: 'Medium', 600: 'Semi Bold', 700: 'Bold', 800: 'Extra Bold', 900: 'Black' };

let COL;
let ALL;
const camel = (segments) => segments.flatMap((s) => s.split(/[-\s]+/)).filter(Boolean)
  .map((w, i) => (i ? w[0].toUpperCase() : w[0].toLowerCase()) + w.slice(1)).join('');
const hexToRgba = (hex) => {
  const v = hex.slice(1);
  const n = (i) => parseInt(v.slice(i, i + 2), 16) / 255;
  return { r: n(0), g: n(2), b: n(4), a: v.length === 8 ? n(6) : 1 };
};
const findVar = (collection, name) => ALL.find((v) => v.variableCollectionId === COL[collection].id && v.name === name);
const V = (name) => {
  const v = findVar('semantic', name);
  if (!v) throw new Error(`semantic 변수 없음: ${name}`);
  return v;
};

// Creates the variable only when missing; existing values are never overwritten.
function ensureVariable(collection, name, type, value, scopes, iosSyntax) {
  let v = findVar(collection, name);
  if (!v) {
    v = figma.variables.createVariable(name, COL[collection], type);
    v.setValueForMode(COL[collection].modes[0].modeId, value);
    ALL.push(v);
  }
  v.scopes = scopes;
  if (iosSyntax) v.setVariableCodeSyntax('iOS', iosSyntax);
  return v;
}

async function setupVariables() {
  const collections = await figma.variables.getLocalVariableCollectionsAsync();
  COL = { primitive: collections.find((c) => c.name === 'primitive'), semantic: collections.find((c) => c.name === 'semantic') };
  if (!COL.primitive || !COL.semantic) {
    throw new Error('primitive/semantic 컬렉션이 없습니다. "MusicSearch Design System" 파일에서 실행하세요.');
  }
  ALL = await figma.variables.getLocalVariablesAsync();
  for (const [collection, name] of REMOVED_VARIABLES) {
    const v = findVar(collection, name);
    if (v) { v.remove(); ALL = ALL.filter((x) => x !== v); }
  }

  for (const [name, hex] of PRIMITIVE_ADDITIONS) ensureVariable('primitive', name, 'COLOR', hexToRgba(hex), []);
  for (const [name, target, scopes] of SEMANTIC_COLOR_ADDITIONS) {
    const alias = { type: 'VARIABLE_ALIAS', id: findVar('primitive', target).id };
    ensureVariable('semantic', name, 'COLOR', alias, scopes, `DSColor.${camel(name.split('/').slice(1))}`);
  }
  for (const [style, [size, lineHeight, weight, letterSpacing]] of Object.entries(TYPOGRAPHY_ADDITIONS)) {
    const base = `typography/${style}`;
    const ios = `DSTypography.${camel(style.split('/'))}`;
    ensureVariable('semantic', `${base}/fontFamily`, 'STRING', 'SF Pro', ['FONT_FAMILY'], ios);
    ensureVariable('semantic', `${base}/fontSize`, 'FLOAT', size, ['FONT_SIZE'], ios);
    ensureVariable('semantic', `${base}/lineHeight`, 'FLOAT', lineHeight, ['LINE_HEIGHT'], ios);
    ensureVariable('semantic', `${base}/fontWeight`, 'FLOAT', weight, ['FONT_WEIGHT'], ios);
    ensureVariable('semantic', `${base}/letterSpacing`, 'FLOAT', letterSpacing, ['LETTER_SPACING'], ios);
  }
}

// ---------- text styles ----------

let TS = {};
async function setupTextStyles() {
  for (const s of Object.values(INTER_STYLE)) await figma.loadFontAsync({ family: 'Inter', style: s });
  await figma.loadFontAsync({ family: 'Roboto Mono', style: 'Medium' });
  const local = await figma.getLocalTextStylesAsync();
  for (const [style, [size, lineHeight, weight, letterSpacing]] of Object.entries(TYPOGRAPHY_ADDITIONS)) {
    let ts = local.find((s) => s.name === style);
    if (!ts) ts = figma.createTextStyle();
    ts.name = style;
    ts.fontName = { family: 'Inter', style: INTER_STYLE[weight] };
    ts.fontSize = size;
    ts.lineHeight = { unit: 'PIXELS', value: lineHeight };
    ts.letterSpacing = { unit: 'PIXELS', value: letterSpacing };
    for (const field of ['fontSize', 'lineHeight', 'letterSpacing', 'fontWeight']) ts.setBoundVariable(field, V(`typography/${style}/${field}`));
    ts.description = 'Figma preview uses Inter as a stand-in for the iOS system font (token fontFamily "SF Pro").';
  }
  TS = Object.fromEntries((await figma.getLocalTextStylesAsync()).map((s) => [s.name, s.id]));
}

// ---------- drawing helpers ----------

const paint = (name, opacity = 1) => {
  const p = figma.variables.setBoundVariableForPaint({ type: 'SOLID', color: { r: 0, g: 0, b: 0 } }, 'color', V(name));
  return opacity === 1 ? p : Object.assign({}, p, { opacity });
};
const VERTICAL_GRADIENT = [[0, 1, 0], [-1, 0, 1]];
const gradient = (stops, transform = [[1, 0, 0], [0, 1, 0]]) => ({
  type: 'GRADIENT_LINEAR', gradientTransform: transform,
  gradientStops: stops.map(([position, hex, alpha = 1]) => ({ position, color: Object.assign(hexToRgba(hex), { a: alpha }) })),
});
const ART = [
  ['#6B5BD6', '#D65B8F'], ['#E94B3C', '#F2D7D0'], ['#F57C1F', '#FDB45C'], ['#2F3B2E', '#9FB59A'],
  ['#1F4E8C', '#7EC8E3'], ['#3A0F2E', '#C2185B'], ['#A68A64', '#ECE1D1'], ['#0F2027', '#2C5364'],
];
const artGradient = (i) => gradient([[0, ART[i % ART.length][0]], [1, ART[i % ART.length][1]]], [[0.8, 0.6, 0], [-0.6, 0.8, 0.4]]);

const text = async (chars, style, color = 'color/text/primary', name) => {
  const t = figma.createText();
  await t.setTextStyleIdAsync(TS[style]);
  t.characters = chars;
  t.fills = [paint(color)];
  if (name) t.name = name;
  return t;
};
const fillText = (t, lines = 1) => {
  t.layoutSizingHorizontal = 'FILL';
  t.textAutoResize = 'HEIGHT';
  t.maxLines = lines;
  t.textTruncation = 'ENDING';
};
const pad = (f, h, v) => {
  if (h) { f.setBoundVariable('paddingLeft', V(h)); f.setBoundVariable('paddingRight', V(h)); }
  if (v) { f.setBoundVariable('paddingTop', V(v)); f.setBoundVariable('paddingBottom', V(v)); }
};
const radius = (f, name) => {
  for (const k of ['topLeftRadius', 'topRightRadius', 'bottomLeftRadius', 'bottomRightRadius']) f.setBoundVariable(k, V(name));
};
const shadow = () => {
  let sh = { type: 'DROP_SHADOW', color: { r: 0, g: 0, b: 0, a: 0.2 }, offset: { x: 0, y: 4 }, radius: 10, spread: 0, visible: true, blendMode: 'NORMAL' };
  sh = figma.variables.setBoundVariableForEffect(sh, 'color', V('color/card/shadow'));
  sh = figma.variables.setBoundVariableForEffect(sh, 'radius', V('effect/card/shadow/radius'));
  return figma.variables.setBoundVariableForEffect(sh, 'offsetY', V('effect/card/shadow/y'));
};
// The single definition of the content-card surface (GlassContainer).
const card = (f, strength) => {
  f.fills = [paint(`color/card/${strength}/fill`)];
  f.strokes = [paint(`color/card/${strength}/stroke`)];
  f.strokeWeight = 1;
  const effects = [shadow()];
  if (strength === 'medium') {
    effects.push(figma.variables.setBoundVariableForEffect({ type: 'BACKGROUND_BLUR', blurType: 'NORMAL', radius: 24, visible: true }, 'radius', V('effect/card/medium/blur')));
  }
  f.effects = effects;
};
// Standard Plugin API only (no MCP-only helpers): a hugging auto-layout frame.
const autoLayout = (direction, name, props = {}) => {
  const f = figma.createFrame();
  f.name = name;
  f.layoutMode = direction;
  f.primaryAxisSizingMode = 'AUTO';
  f.counterAxisSizingMode = 'AUTO';
  f.fills = [];
  f.clipsContent = false;
  Object.assign(f, props);
  return f;
};

// ---------- pages ----------

const PAGE = {};
async function setupPages() {
  for (const name of ['Tokens', 'Components', 'Screens']) {
    let p = figma.root.children.find((x) => x.name === name);
    if (!p) { p = figma.createPage(); p.name = name; }
    PAGE[name] = p;
  }
}
async function clearPage(page) {
  await figma.setCurrentPageAsync(page);
  for (const child of [...page.children]) child.remove();
}

let cursorY = 0;
const SET_WIDTH = 1240;
function place(node) {
  node.x = 0;
  node.y = cursorY;
  cursorY += node.height + 96;
}
function makeSet(name, comps, description, wrapWidth = SET_WIDTH) {
  const set = figma.combineAsVariants(comps, PAGE.Components);
  set.name = name;
  set.description = description;
  set.layoutMode = 'HORIZONTAL';
  set.layoutWrap = 'WRAP';
  set.itemSpacing = 32;
  set.counterAxisSpacing = 32;
  set.paddingLeft = set.paddingRight = set.paddingTop = set.paddingBottom = 40;
  set.primaryAxisSizingMode = 'FIXED';
  set.counterAxisSizingMode = 'AUTO';
  set.counterAxisAlignItems = 'MIN';
  set.resize(wrapWidth, set.height);
  set.fills = [paint('color/surface/base')];
  set.cornerRadius = 24;
  place(set);
  return set;
}
const component = (variantName, direction) => {
  const c = figma.createComponent();
  PAGE.Components.appendChild(c);
  c.name = variantName;
  c.fills = [];
  if (direction) {
    c.layoutMode = direction;
    c.primaryAxisSizingMode = 'AUTO';
    c.counterAxisSizingMode = 'AUTO';
  }
  return c;
};
const variant = (set, name) => {
  const c = set.findOne((n) => n.type === 'COMPONENT' && n.name === name);
  if (!c) throw new Error(`${set.name}: 변형 없음 ${name}`);
  return c;
};
const propKey = (instance, prop) => Object.keys(instance.componentProperties).find((k) => k.split('#')[0] === prop);
const setProps = (instance, props) => {
  const resolved = {};
  for (const [prop, value] of Object.entries(props)) {
    const key = propKey(instance, prop);
    if (key) resolved[key] = value;
  }
  instance.setProperties(resolved);
  return instance;
};

// ---------- icons ----------

const STROKE = 'fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"';
const FILL = 'fill="#FFFFFF"';
const ICONS = {
  search: [STROKE, '<circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>'],
  folder: [FILL, '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>'],
  back: [STROKE, '<path d="M15 5l-7 7 7 7"/>'],
  close: [STROKE, '<path d="M6 6l12 12M18 6L6 18"/>'],
  plus: [STROKE, '<path d="M12 5v14M5 12h14"/>'],
  filter: [STROKE, '<circle cx="12" cy="12" r="9"/><path d="M8 10h8M9.5 13h5M11 16h2"/>'],
  flame: [FILL, '<path d="M12 2c1 3.5 6 5.5 6 11a6 6 0 0 1-12 0c0-2.6 1.3-4.4 2.6-5.6.2 2.2 1.2 3.4 2.4 3.6-.4-3.4.2-6.2 1-9z"/>'],
  mic: [STROKE, '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>'],
  home: [FILL, '<path d="M3 11.5L12 4l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z"/>'],
  chart: [FILL, '<rect x="3" y="12" width="4" height="9" rx="1"/><rect x="10" y="6" width="4" height="15" rx="1"/><rect x="17" y="9" width="4" height="12" rx="1"/>'],
  gear: [STROKE, '<circle cx="12" cy="12" r="3.2"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>'],
  star: [FILL, '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>'],
  bookmark: [FILL, '<path d="M6 3h12v18l-6-4.2L6 21z"/>'],
  more: [FILL, '<circle cx="5" cy="12" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="19" cy="12" r="1.8"/>'],
  note: [STROKE, '<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>'],
  cloudRain: [FILL, '<path d="M7 15a4 4 0 0 1-.6-7.96A5.5 5.5 0 0 1 17.1 8.6 3.5 3.5 0 0 1 17 15z"/><path d="M8 18l-1 3M12 18l-1 3M16 18l-1 3" fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round"/>'],
  check: [STROKE, '<path d="M5 12.5l4.5 4.5L19 7"/>'],
};
const ICON = {};
const recolor = (node, colorVar) => {
  const nodes = 'findAll' in node ? node.findAll(() => true) : [];
  for (const n of [node, ...nodes]) {
    if (n.type !== 'VECTOR' && n.type !== 'ELLIPSE' && n.type !== 'RECTANGLE' && n.type !== 'BOOLEAN_OPERATION') continue;
    if (Array.isArray(n.fills) && n.fills.length) n.fills = [paint(colorVar)];
    if (Array.isArray(n.strokes) && n.strokes.length) n.strokes = [paint(colorVar)];
  }
};
async function buildIcons() {
  const frame = autoLayout('HORIZONTAL', 'Icons', { itemSpacing: 24 });
  PAGE.Components.appendChild(frame);
  pad(frame, 'space/lg', 'space/lg');
  frame.fills = [paint('color/surface/base')];
  frame.cornerRadius = 24;
  for (const [name, [attrs, body]] of Object.entries(ICONS)) {
    const svg = figma.createNodeFromSvg(`<svg width="24" height="24" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><g ${attrs}>${body}</g></svg>`);
    const c = figma.createComponent();
    c.name = `Icon/${name}`;
    c.resize(24, 24);
    c.fills = [];
    for (const child of [...svg.children]) c.appendChild(child);
    svg.remove();
    recolor(c, 'color/text/primary');
    c.description = 'Stand-in for the matching SF Symbol used in the iOS app.';
    frame.appendChild(c);
    ICON[name] = c;
  }
  place(frame);
}
const icon = (name, colorVar = 'color/text/primary', size = 24) => {
  const i = ICON[name].createInstance();
  if (size !== 24) i.rescale(size / 24);
  if (colorVar !== 'color/text/primary') recolor(i, colorVar);
  i.name = 'icon';
  return i;
};
const equalizer = () => {
  const eq = autoLayout('HORIZONTAL', 'equalizer', { itemSpacing: 2, counterAxisAlignItems: 'MAX' });
  for (const h of [8, 14, 5]) {
    const r = figma.createRectangle();
    r.resize(3, h);
    r.cornerRadius = 1;
    r.fills = [paint('color/accent/tint')];
    eq.appendChild(r);
  }
  return eq;
};

// ---------- components ----------

const SETS = {};

async function buildArtwork() {
  const comps = [];
  for (const [size, px] of [['compact', 48], ['regular', 56], ['large', 160]]) {
    for (const content of ['image', 'placeholder']) {
      const c = component(`size=${size}, content=${content}`, 'HORIZONTAL');
      c.primaryAxisAlignItems = 'CENTER';
      c.counterAxisAlignItems = 'CENTER';
      c.primaryAxisSizingMode = 'FIXED';
      c.counterAxisSizingMode = 'FIXED';
      c.resize(px, px);
      c.clipsContent = true;
      if (size !== 'large') { c.setBoundVariable('width', V(`size/artwork/${size}`)); c.setBoundVariable('height', V(`size/artwork/${size}`)); }
      radius(c, size === 'large' ? 'radius/lg' : 'radius/sm');
      if (content === 'image') c.fills = [artGradient(0)];
      else { c.fills = [paint('color/surface/raised')]; c.appendChild(icon('note', 'color/text/secondary', size === 'large' ? 40 : 20)); }
      comps.push(c);
    }
  }
  SETS.Artwork = makeSet('Artwork', comps, 'Album artwork: remote/local image or placeholder. Spec: Docs/design-system/components/Artwork.md');
}
const artwork = (size, artIndex = 0, px) => {
  const i = variant(SETS.Artwork, `size=${size}, content=image`).createInstance();
  if (artIndex) i.fills = [artGradient(artIndex)];
  if (px) i.resize(px, px);
  i.name = 'artwork';
  return i;
};

async function buildGlassContainer() {
  const comps = [];
  for (const strength of ['weak', 'medium']) {
    const c = component(`strength=${strength}`, 'VERTICAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(240, 96);
    card(c, strength);
    radius(c, 'radius/lg');
    pad(c, 'space/md', 'space/md');
    c.appendChild(await text(`card / ${strength}`, 'label/md', 'color/text/secondary', 'label'));
    comps.push(c);
  }
  SETS.GlassContainer = makeSet('GlassContainer', comps, 'The only definition of the content-card surface. Other components never draw their own surface. Spec: Docs/design-system/components/GlassContainer.md');
}

async function buildRankBadge() {
  const comps = [];
  for (const [kind, label, style, color] of [
    ['list', '4', 'title/md', 'color/text/primary'],
    ['podium-first', '1', 'rank/lg', 'color/text/primary'],
    ['podium-other', '2', 'rank/md', 'color/text/secondary'],
  ]) {
    const c = component(`kind=${kind}`, 'HORIZONTAL');
    c.primaryAxisAlignItems = 'CENTER';
    if (kind === 'list') { c.primaryAxisSizingMode = 'FIXED'; c.resize(28, c.height); }
    c.appendChild(await text(label, style, color, 'rank'));
    comps.push(c);
  }
  SETS.RankBadge = makeSet('RankBadge', comps, 'Chart rank number. list = inside a row; podium = large numeral over the podium card. Spec: Docs/design-system/components/RankBadge.md');
}

async function buildTrendIndicator() {
  const comps = [];
  for (const [trend, label] of [['up', '▲ 3'], ['down', '▼ 2'], ['flat', '–']]) {
    const c = component(`trend=${trend}`, 'HORIZONTAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.resize(32, c.height);
    c.primaryAxisAlignItems = 'CENTER';
    c.appendChild(await text(label, 'label/sm', `color/trend/${trend}`, 'trend'));
    comps.push(c);
  }
  SETS.TrendIndicator = makeSet('TrendIndicator', comps, 'Rank change; the symbol carries the meaning, not only color. Fixed 32pt column so rows align. Spec: Docs/design-system/components/TrendIndicator.md');
}

async function buildChip() {
  const comps = [];
  for (const [kind, selected, label] of [['filter', 'false', 'Rock'], ['filter', 'true', '전체'], ['tag', 'false', 'R&B'], ['input', 'false', '#드라이브']]) {
    const c = component(`kind=${kind}, selected=${selected}`, 'HORIZONTAL');
    c.counterAxisAlignItems = 'CENTER';
    c.setBoundVariable('itemSpacing', V('space/xxs'));
    radius(c, kind === 'tag' ? 'radius/xs' : 'radius/full');
    if (kind === 'tag') { c.paddingLeft = c.paddingRight = 6; c.paddingTop = c.paddingBottom = 2; } else pad(c, 'space/sm', 'space/xxs');
    const on = selected === 'true';
    c.fills = [paint(on ? 'color/accent/primary' : 'color/surface/overlay')];
    c.appendChild(await text(label, kind === 'tag' ? 'label/sm' : 'label/md', on ? 'color/text/onAccent' : 'color/text/primary', 'label'));
    if (kind === 'input') c.appendChild(icon('close', 'color/text/secondary', 12));
    comps.push(c);
  }
  SETS.Chip = makeSet('Chip', comps, 'filter (selectable), tag (genre label in rows), input (removable, ARC-017). Spec: Docs/design-system/components/Chip.md');
  const set = SETS.Chip;
  const labelKey = set.addComponentProperty('label', 'TEXT', 'Rock');
  for (const c of set.children) c.findOne((n) => n.name === 'label').componentPropertyReferences = { characters: labelKey };
}

async function buildButton() {
  const KIND = {
    primary: { fg: 'color/text/onAccent', label: '저장' },
    secondary: { fg: 'color/text/primary', label: '취소' },
    destructive: { fg: 'color/text/primary', label: '연결 해제' },
    icon: { fg: 'color/text/primary' },
    floating: { fg: 'color/text/onAccent' },
  };
  const comps = [];
  for (const [kind, k] of Object.entries(KIND)) {
    for (const state of ['default', 'pressed', 'disabled', 'loading']) {
      const c = component(`kind=${kind}, state=${state}`, 'HORIZONTAL');
      c.primaryAxisAlignItems = 'CENTER';
      c.counterAxisAlignItems = 'CENTER';
      c.setBoundVariable('itemSpacing', V('space/xs'));
      radius(c, 'radius/full');
      const round = kind === 'icon' || kind === 'floating';
      if (round) {
        c.primaryAxisSizingMode = 'FIXED';
        c.counterAxisSizingMode = 'FIXED';
        const px = kind === 'icon' ? 44 : 56;
        c.resize(px, px);
        if (kind === 'icon') { c.setBoundVariable('width', V('size/touchTarget')); c.setBoundVariable('height', V('size/touchTarget')); }
      } else {
        pad(c, 'space/md', null);
        c.paddingTop = c.paddingBottom = 10;
        c.minHeight = 44;
      }
      const disabled = state === 'disabled';
      if (kind === 'primary' || kind === 'floating') { c.fills = [paint(disabled ? 'color/surface/overlay' : 'color/accent/primary')]; if (kind === 'floating') c.effects = [shadow()]; }
      else if (kind === 'destructive') c.fills = [paint(disabled ? 'color/surface/overlay' : 'color/status/error')];
      else card(c, 'medium');
      const fg = disabled ? 'color/text/disabled' : k.fg;
      if (state === 'loading') {
        const spin = figma.createEllipse();
        spin.name = 'spinner';
        spin.resize(16, 16);
        spin.arcData = { startingAngle: 0, endingAngle: 4.7, innerRadius: 0.75 };
        spin.fills = [paint(fg)];
        c.appendChild(spin);
      } else if (round) {
        c.appendChild(icon(kind === 'floating' ? 'plus' : 'search', fg, kind === 'floating' ? 28 : 20));
      } else {
        c.appendChild(await text(k.label, 'title/md', fg, 'label'));
      }
      if (state === 'pressed') c.opacity = 0.8;
      comps.push(c);
    }
  }
  SETS.Button = makeSet('Button', comps, 'primary (white capsule), secondary (glass capsule), destructive, icon (glass circle, swap the icon), floating (white +). 44pt minimum target. Spec: Docs/design-system/components/Button.md');
  const set = SETS.Button;
  const labelKey = set.addComponentProperty('label', 'TEXT', '저장');
  for (const c of set.children) {
    const label = c.findOne((n) => n.name === 'label');
    if (label) label.componentPropertyReferences = { characters: labelKey };
  }
}
const iconButton = (iconName) => {
  const b = variant(SETS.Button, 'kind=icon, state=default').createInstance();
  const inner = b.findOne((n) => n.name === 'icon' && n.type === 'INSTANCE');
  if (inner) inner.swapComponent(ICON[iconName]);
  b.name = `icon button / ${iconName}`;
  return b;
};

async function buildSearchField() {
  const comps = [];
  for (const state of ['empty', 'focused', 'filled']) {
    const c = component(`state=${state}`, 'HORIZONTAL');
    c.counterAxisAlignItems = 'CENTER';
    c.primaryAxisSizingMode = 'FIXED';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(310, 44);
    c.setBoundVariable('height', V('size/touchTarget'));
    c.fills = [paint('color/surface/overlay')];
    radius(c, 'radius/full');
    pad(c, 'space/sm', null);
    c.setBoundVariable('itemSpacing', V('space/xs'));
    if (state === 'focused') { c.strokes = [paint('color/border/default')]; c.strokeWeight = 1; }
    c.appendChild(icon('search', 'color/text/secondary', 18));
    const t = await text(state === 'filled' ? 'NewJeans' : '아티스트, 곡 제목 검색', 'body/md', state === 'filled' ? 'color/text/primary' : 'color/text/secondary', 'text');
    c.appendChild(t);
    fillText(t);
    if (state === 'filled') c.appendChild(icon('close', 'color/text/secondary', 14));
    comps.push(c);
  }
  SETS.SearchField = makeSet('System / SearchField', comps, 'Reference only: platform search bar (iOS UISearchController / .searchable, Android Material 3 SearchBar) per ADR-0009. Not a design-system component to implement in apps. Spec: Docs/design-system/components/SearchField.md');
}

async function buildSegmentedControl() {
  const comps = [];
  for (const content of ['icon', 'text']) {
    const c = component(`content=${content}`, 'HORIZONTAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.resize(361, 36);
    card(c, 'weak');
    radius(c, 'radius/full');
    c.paddingLeft = c.paddingRight = c.paddingTop = c.paddingBottom = 3;
    const items = content === 'icon' ? ['flame', 'mic'] : ['Tracks', 'Artists'];
    for (const [i, item] of items.entries()) {
      const seg = autoLayout('HORIZONTAL', `segment ${i + 1}`, { primaryAxisAlignItems: 'CENTER', counterAxisAlignItems: 'CENTER' });
      c.appendChild(seg);
      seg.layoutSizingHorizontal = 'FILL';
      seg.paddingTop = seg.paddingBottom = 5;
      radius(seg, 'radius/full');
      const selected = i === 0;
      if (selected) seg.fills = [paint('color/accent/primary')];
      const fg = selected ? 'color/text/onAccent' : 'color/text/secondary';
      seg.appendChild(content === 'icon' ? icon(item, fg, 18) : await text(item, 'label/md', fg, 'label'));
    }
    comps.push(c);
  }
  SETS.SegmentedControl = makeSet('SegmentedControl', comps, 'Chart Tracks/Artists switch. iOS uses the system control; this records the app styling (white selected segment). Spec: Docs/design-system/components/SegmentedControl.md');
}

async function buildSectionHeader() {
  const comps = [];
  for (const action of ['none', 'text', 'icon']) {
    const c = component(`action=${action}`, 'HORIZONTAL');
    c.counterAxisAlignItems = 'CENTER';
    c.primaryAxisSizingMode = 'FIXED';
    c.resize(361, 40);
    pad(c, null, 'space/xs');
    const t = await text('최근 기록한 음악', 'headline/md', 'color/text/primary', 'title');
    c.appendChild(t);
    fillText(t);
    if (action === 'text') c.appendChild(await text('전체 보기', 'label/md', 'color/text/secondary', 'action'));
    if (action === 'icon') c.appendChild(icon('filter', 'color/text/secondary', 22));
    comps.push(c);
  }
  SETS.SectionHeader = makeSet('SectionHeader', comps, 'Section title with optional trailing action. Heading trait for VoiceOver. Spec: Docs/design-system/components/SectionHeader.md');
  const titleKey = SETS.SectionHeader.addComponentProperty('title', 'TEXT', '최근 기록한 음악');
  for (const c of SETS.SectionHeader.children) c.findOne((n) => n.name === 'title').componentPropertyReferences = { characters: titleKey };
}

async function buildTrackRow() {
  const comps = [];
  for (const size of ['compact', 'regular']) {
    for (const state of ['default', 'playing', 'saved']) {
      const c = component(`size=${size}, state=${state}`, 'HORIZONTAL');
      c.counterAxisAlignItems = 'CENTER';
      c.primaryAxisSizingMode = 'FIXED';
      c.resize(361, 64);
      c.setBoundVariable('itemSpacing', V('space/sm'));
      pad(c, 'space/sm', size === 'compact' ? 'space/xs' : 'space/sm');
      radius(c, 'radius/lg');
      card(c, state === 'playing' ? 'medium' : 'weak');

      const rank = variant(SETS.RankBadge, 'kind=list').createInstance();
      rank.name = 'rank';
      c.appendChild(rank);
      c.appendChild(artwork(size));
      const col = autoLayout('VERTICAL', 'text', { itemSpacing: 2 });
      c.appendChild(col);
      col.layoutSizingHorizontal = 'FILL';
      const title = await text('Hype Boy', 'title/md', 'color/text/primary', 'title');
      col.appendChild(title);
      fillText(title);
      const subtitle = await text('NewJeans', 'body/sm', 'color/text/secondary', 'subtitle');
      col.appendChild(subtitle);
      fillText(subtitle);

      const meta = autoLayout('VERTICAL', 'meta', { itemSpacing: 6, counterAxisAlignItems: 'MAX' });
      c.appendChild(meta);
      meta.appendChild(setProps(variant(SETS.Chip, 'kind=tag, selected=false').createInstance(), { label: 'R&B' }));
      const rating = autoLayout('HORIZONTAL', 'rating', { itemSpacing: 2, counterAxisAlignItems: 'CENTER' });
      meta.appendChild(rating);
      rating.appendChild(icon('star', 'color/text/secondary', 10));
      rating.appendChild(await text('3.0', 'label/sm', 'color/text/secondary', 'ratingValue'));

      const trend = variant(SETS.TrendIndicator, 'trend=up').createInstance();
      trend.name = 'trend';
      c.appendChild(trend);
      const trailing = state === 'playing' ? equalizer() : icon(state === 'saved' ? 'bookmark' : 'more', 'color/text/secondary', 18);
      trailing.name = 'trailing';
      c.appendChild(trailing);
      comps.push(c);
    }
  }
  const set = makeSet('TrackRow', comps, 'Track list row on the glass surface. Booleans: rank (chart rank inside the row), meta (genre tag + rating, archive), trend (chart). state: playing (COM-009), saved (ARC-016). Gestures belong to the cell. Spec: Docs/design-system/components/TrackRow.md');
  const keys = {
    rank: set.addComponentProperty('rank', 'BOOLEAN', false),
    meta: set.addComponentProperty('meta', 'BOOLEAN', false),
    trend: set.addComponentProperty('trend', 'BOOLEAN', false),
    trailing: set.addComponentProperty('trailing', 'BOOLEAN', true),
    title: set.addComponentProperty('title', 'TEXT', 'Hype Boy'),
    subtitle: set.addComponentProperty('subtitle', 'TEXT', 'NewJeans'),
  };
  for (const c of set.children) {
    for (const name of ['rank', 'meta', 'trend', 'trailing']) c.findOne((n) => n.name === name).componentPropertyReferences = { visible: keys[name] };
    c.findOne((n) => n.name === 'title').componentPropertyReferences = { characters: keys.title };
    c.findOne((n) => n.name === 'subtitle').componentPropertyReferences = { characters: keys.subtitle };
  }
  SETS.TrackRow = set;
}
const trackRow = (size, state, props, artIndex) => {
  const i = setProps(variant(SETS.TrackRow, `size=${size}, state=${state}`).createInstance(), props);
  if (artIndex) {
    const art = i.findOne((n) => n.name === 'artwork');
    if (art) art.fills = [artGradient(artIndex)];
  }
  return i;
};

async function buildTrackCard() {
  const comps = [];
  const SIZE = { overlay: { medium: [220, 260], large: [300, 250] }, caption: { medium: 140, large: 200 } };
  for (const layout of ['overlay', 'caption']) {
    for (const size of ['medium', 'large']) {
      for (const state of ['default', 'playing', 'saved']) {
        let c;
        if (layout === 'overlay') {
          const [w, h] = SIZE.overlay[size];
          c = component(`layout=overlay, size=${size}, state=${state}`);
          c.resize(w, h);
          c.clipsContent = true;
          radius(c, 'radius/xl');
          c.strokes = [paint('color/card/weak/stroke')];
          c.strokeWeight = 1;
          c.effects = [shadow()];
          const art = artwork('large', 0, w);
          art.resize(w, h);
          art.x = 0; art.y = 0;
          c.appendChild(art);
          const scrim = figma.createRectangle();
          scrim.name = 'scrim';
          scrim.resize(w, h * 0.55);
          scrim.y = h * 0.45;
          scrim.fills = [gradient([[0, '#000000', 0], [1, '#000000', 0.75]], VERTICAL_GRADIENT)];
          c.appendChild(scrim);
          const textBlock = autoLayout('VERTICAL', 'caption', { itemSpacing: 2 });
          c.appendChild(textBlock);
          textBlock.x = 14;
          textBlock.y = h - (size === 'large' ? 62 : 52);
          textBlock.appendChild(await text('Alison', size === 'large' ? 'headline/md' : 'title/md', 'color/text/primary', 'title'));
          textBlock.appendChild(await text('Slowdive', 'body/sm', 'color/text/secondary', 'subtitle'));
          if (state !== 'default') {
            const badge = state === 'playing' ? equalizer() : icon('bookmark', 'color/text/primary', 18);
            badge.name = 'state';
            c.appendChild(badge);
            badge.x = w - 30; badge.y = 14;
          }
        } else {
          const px = SIZE.caption[size];
          c = component(`layout=caption, size=${size}, state=${state}`, 'VERTICAL');
          c.counterAxisAlignItems = 'CENTER';
          c.setBoundVariable('itemSpacing', V('space/sm'));
          const art = artwork('large', 0, px);
          art.effects = [shadow()];
          c.appendChild(art);
          const labels = autoLayout('VERTICAL', 'caption', { itemSpacing: 2, counterAxisAlignItems: 'CENTER' });
          c.appendChild(labels);
          labels.appendChild(await text('Love on the Brain', size === 'large' ? 'headline/md' : 'title/md', 'color/text/primary', 'title'));
          labels.appendChild(await text('Rihanna', 'body/sm', 'color/text/secondary', 'subtitle'));
          if (state !== 'default') {
            const badge = state === 'playing' ? equalizer() : icon('bookmark', 'color/text/secondary', 14);
            badge.name = 'state';
            labels.appendChild(badge);
          }
        }
        comps.push(c);
      }
    }
  }
  const set = makeSet('TrackCard', comps, 'Artwork-first card. overlay = title over the artwork with a scrim (Digging); caption = title below the artwork (weather carousel). Spec: Docs/design-system/components/TrackCard.md');
  const keys = { title: set.addComponentProperty('title', 'TEXT', 'Alison'), subtitle: set.addComponentProperty('subtitle', 'TEXT', 'Slowdive') };
  for (const c of set.children) {
    c.findOne((n) => n.name === 'title').componentPropertyReferences = { characters: keys.title };
    c.findOne((n) => n.name === 'subtitle').componentPropertyReferences = { characters: keys.subtitle };
  }
  SETS.TrackCard = set;
}
const trackCard = (name, props, artIndex) => {
  const i = setProps(variant(SETS.TrackCard, name).createInstance(), props);
  const art = i.findOne((n) => n.name === 'artwork');
  if (art && artIndex) art.fills = [artGradient(artIndex)];
  return i;
};

async function buildPodiumCard() {
  const comps = [];
  for (const rank of ['1', '2', '3']) {
    const first = rank === '1';
    const c = component(`rank=${rank}`, 'VERTICAL');
    c.counterAxisAlignItems = 'CENTER';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(first ? 124 : 104, 160);
    c.primaryAxisSizingMode = 'AUTO';
    c.setBoundVariable('itemSpacing', V('space/xs'));
    pad(c, 'space/sm', 'space/sm');
    radius(c, 'radius/xl');
    card(c, 'weak');
    c.clipsContent = false;
    const art = artwork('large', 0, first ? 96 : 72);
    c.appendChild(art);
    const name = await text(first ? 'Ariana Grande' : 'Olivia Rodrigo', first ? 'title/md' : 'label/md', 'color/text/primary', 'name');
    c.appendChild(name);
    name.layoutSizingHorizontal = 'FILL';
    name.textAlignHorizontal = 'CENTER';
    name.textAutoResize = 'HEIGHT';
    name.maxLines = 2;
    name.textTruncation = 'ENDING';
    const trend = variant(SETS.TrendIndicator, first ? 'trend=flat' : 'trend=up').createInstance();
    trend.name = 'trend';
    c.appendChild(trend);
    const numeral = variant(SETS.RankBadge, first ? 'kind=podium-first' : 'kind=podium-other').createInstance();
    numeral.name = 'numeral';
    c.appendChild(numeral);
    numeral.layoutPositioning = 'ABSOLUTE';
    numeral.x = -8;
    numeral.y = first ? -18 : -12;
    numeral.findOne((n) => n.type === 'TEXT').characters = rank;
    comps.push(c);
  }
  const set = makeSet('PodiumCard', comps, 'Chart top-3 card: large rank numeral over a glass card (1st larger and raised). Replaces PodiumCell. Spec: Docs/design-system/components/PodiumCard.md (to be added)');
  const nameKey = set.addComponentProperty('name', 'TEXT', 'Ariana Grande');
  for (const c of set.children) c.findOne((n) => n.name === 'name').componentPropertyReferences = { characters: nameKey };
  SETS.PodiumCard = set;
}

async function buildEmptyState() {
  const comps = [];
  for (const action of ['false', 'true']) {
    const c = component(`action=${action}`, 'VERTICAL');
    c.counterAxisAlignItems = 'CENTER';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(361, 200);
    c.setBoundVariable('itemSpacing', V('space/sm'));
    pad(c, 'space/md', 'space/lg');
    c.appendChild(icon('note', 'color/text/secondary', 32));
    c.appendChild(await text('검색 결과가 없습니다', 'title/md', 'color/text/primary', 'title'));
    c.appendChild(await text('다른 키워드로 검색해 보세요', 'body/sm', 'color/text/secondary', 'description'));
    if (action === 'true') c.appendChild(setProps(variant(SETS.Button, 'kind=secondary, state=default').createInstance(), { label: '다시 시도' }));
    comps.push(c);
  }
  SETS.EmptyState = makeSet('EmptyState', comps, 'Empty content guidance; copy comes from the screen. Spec: Docs/design-system/components/EmptyState.md');
}

async function buildLoadingIndicator() {
  const comps = [];
  for (const kind of ['inline', 'fullscreen']) {
    const c = component(`kind=${kind}`, 'VERTICAL');
    c.primaryAxisAlignItems = 'CENTER';
    c.counterAxisAlignItems = 'CENTER';
    if (kind === 'fullscreen') {
      c.primaryAxisSizingMode = 'FIXED';
      c.counterAxisSizingMode = 'FIXED';
      c.resize(361, 200);
      c.fills = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 }, opacity: 0.6 }];
    }
    const spin = figma.createEllipse();
    spin.name = 'spinner';
    spin.resize(kind === 'inline' ? 20 : 28, kind === 'inline' ? 20 : 28);
    spin.arcData = { startingAngle: 0, endingAngle: 4.7, innerRadius: 0.75 };
    spin.fills = [paint('color/text/secondary')];
    c.appendChild(spin);
    comps.push(c);
  }
  SETS.LoadingIndicator = makeSet('LoadingIndicator', comps, 'Progress indicator; announced as "불러오는 중". Spec: Docs/design-system/components/LoadingIndicator.md');
}

async function buildToast() {
  const KIND = {
    info: ['note', 'color/text/primary', '미리듣기는 30초까지 재생돼요'],
    success: ['check', 'color/status/success', '보관함에 담았어요'],
    error: ['close', 'color/status/error', '보관하지 못했어요'],
  };
  const comps = [];
  for (const [kind, [iconName, color, message]] of Object.entries(KIND)) {
    for (const action of ['false', 'true']) {
      const c = component(`kind=${kind}, action=${action}`, 'HORIZONTAL');
      c.counterAxisAlignItems = 'CENTER';
      c.primaryAxisSizingMode = 'FIXED';
      c.resize(361, 52);
      card(c, 'medium');
      radius(c, 'radius/xl');
      pad(c, 'space/md', 'space/sm');
      c.setBoundVariable('itemSpacing', V('space/sm'));
      c.appendChild(icon(iconName, color, 18));
      const msg = await text(message, 'body/sm', 'color/text/primary', 'message');
      c.appendChild(msg);
      fillText(msg, 2);
      if (action === 'true') c.appendChild(await text(kind === 'error' ? '재시도' : '실행 취소', 'label/md', 'color/accent/tint', 'action'));
      comps.push(c);
    }
  }
  SETS.Toast = makeSet('Toast', comps, 'Short result notice (new): one-touch bookmark feedback and nudges (ARC-016). Spec: Docs/design-system/components/Toast.md');
}

async function buildBlurredBackdrop() {
  const comps = [];
  const W = 393;
  const H = 852;
  const rgb = (hex) => { const { r, g, b } = hexToRgba(hex); return { r, g, b }; };
  for (const source of ['image', 'weather', 'dark']) {
    const c = component(`source=${source}`);
    c.resize(W, H);
    c.clipsContent = true;
    c.fills = [paint('color/background/base')];
    const blob = (x, y, size, hex, alpha) => {
      const e = figma.createEllipse();
      e.resize(size, size);
      e.x = x; e.y = y;
      e.fills = [{ type: 'SOLID', color: rgb(hex), opacity: alpha }];
      e.effects = [{ type: 'LAYER_BLUR', blurType: 'NORMAL', radius: 80, visible: true }];
      c.appendChild(e);
    };
    if (source === 'image') {
      // The featured track's artwork, enlarged and blurred (Chart: #1 track, Digging: seed track).
      // Screens replace this fill with the featured artwork.
      const art = figma.createRectangle();
      art.name = 'art';
      art.resize(W + 160, H + 160);
      art.x = -80; art.y = -80;
      art.fills = [artGradient(0)];
      art.effects = [{ type: 'LAYER_BLUR', blurType: 'NORMAL', radius: 60, visible: true }];
      c.appendChild(art);
    } else if (source === 'weather') {
      // Literal stops; values mirror color/weather/rain/{top,bottom} (bound gradient stops did not render).
      c.fills = [gradient([[0, '#334D66'], [1, '#1A2633']], VERTICAL_GRADIENT)];
    } else {
      blob(-120, -60, 320, '#3A3A3C', 0.7);
      blob(200, 380, 300, '#2C2C2E', 0.6);
    }
    if (source !== 'weather') {
      // Literal paint: a variable-bound paint lost its opacity and covered the backdrop.
      const overlay = figma.createRectangle();
      overlay.name = 'overlay';
      overlay.resize(W, H);
      overlay.fills = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 }, opacity: 0.35 }];
      c.appendChild(overlay);
    }
    comps.push(c);
  }
  SETS.BlurredBackdrop = makeSet('BlurredBackdrop', comps, 'Full-screen background: blurred artwork (image), weather gradient (bound to color/weather/*), or dark. Solid background.base with Reduce Transparency. Spec: Docs/design-system/components/BlurredBackdrop.md', 1400);
}

async function buildTabBar() {
  const TABS = [['weather', 'home', 'Weather'], ['search', 'search', 'Search'], ['archive', 'folder', 'Archive'], ['chart', 'chart', 'Chart'], ['settings', 'gear', 'Settings']];
  const comps = [];
  for (const [selected] of TABS) {
    const c = component(`selected=${selected}`, 'HORIZONTAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(361, 62);
    c.cornerRadius = 26;
    card(c, 'medium');
    c.paddingLeft = c.paddingRight = c.paddingTop = c.paddingBottom = 4;
    for (const [key, iconName, label] of TABS) {
      const on = key === selected;
      const item = autoLayout('VERTICAL', `tab ${key}`, { itemSpacing: 2, primaryAxisAlignItems: 'CENTER', counterAxisAlignItems: 'CENTER' });
      c.appendChild(item);
      item.layoutSizingHorizontal = 'FILL';
      item.layoutSizingVertical = 'FILL';
      item.cornerRadius = 22;
      if (on) item.fills = [paint('color/card/medium/fill')];
      const color = on ? 'color/tabBar/selected' : 'color/tabBar/normal';
      item.appendChild(icon(iconName, color, 22));
      const t = await text(label, 'label/sm', color, 'label');
      t.fontSize = 10;
      item.appendChild(t);
    }
    comps.push(c);
  }
  SETS.TabBar = makeSet('System / TabBar', comps, 'Reference only: system UITabBar (floating Liquid Glass) styled by the app with tabBar/selected (#7DDEF5) and tabBar/normal (white 60%). Not a design-system component to implement.');
}

// ---------- tokens specimen ----------

async function buildTokensSpecimen() {
  await figma.setCurrentPageAsync(PAGE.Tokens);
  const old = PAGE.Tokens.findOne((n) => n.name === 'Tokens Specimen');
  if (old) old.remove();
  const root = autoLayout('VERTICAL', 'Tokens Specimen', { itemSpacing: 40 });
  root.fills = [paint('color/background/base')];
  root.paddingLeft = root.paddingRight = root.paddingTop = root.paddingBottom = 48;
  PAGE.Tokens.appendChild(root);
  root.appendChild(await text('MusicSearch Design Tokens', 'display/lg'));
  root.appendChild(await text('Semantic layer (collection "semantic", mode "dark"). Figma → Tokens Studio → tokens.json → DesignTokens.swift', 'body/sm', 'color/text/secondary'));
  const colorVars = ALL.filter((v) => v.variableCollectionId === COL.semantic.id && v.resolvedType === 'COLOR');
  const groups = [...new Set(colorVars.map((v) => v.name.split('/')[1]))];
  for (const g of groups) {
    const section = autoLayout('VERTICAL', `color/${g}`, { itemSpacing: 12 });
    root.appendChild(section);
    section.appendChild(await text(g, 'headline/md'));
    const row = autoLayout('HORIZONTAL', 'swatches', { itemSpacing: 16 });
    section.appendChild(row);
    for (const v of colorVars.filter((x) => x.name.split('/')[1] === g)) {
      const cell = autoLayout('VERTICAL', v.name, { itemSpacing: 8 });
      row.appendChild(cell);
      const sw = figma.createRectangle();
      sw.resize(120, 64);
      sw.cornerRadius = 12;
      sw.fills = [paint(v.name)];
      sw.strokes = [paint('color/border/subtle')];
      sw.strokeWeight = 1;
      cell.appendChild(sw);
      cell.appendChild(await text(v.name.replace('color/', ''), 'mono/sm', 'color/text/secondary'));
    }
  }
  const typeSection = autoLayout('VERTICAL', 'typography', { itemSpacing: 16 });
  root.appendChild(typeSection);
  typeSection.appendChild(await text('typography', 'headline/md'));
  for (const name of Object.keys(TS)) {
    const line = autoLayout('HORIZONTAL', name, { itemSpacing: 24, counterAxisAlignItems: 'CENTER' });
    typeSection.appendChild(line);
    line.appendChild(await text(name, 'mono/sm', 'color/text/secondary'));
    line.appendChild(await text(name.startsWith('rank') ? '1 2 3' : 'Hype Boy — 하입보이', name));
  }
}

// ---------- screens ----------

const SCREEN_W = 393;
const SCREEN_H = 852;
let screenX = 0;

async function screen(name, backdrop, tab, navTitle, backdropArt) {
  const s = autoLayout('VERTICAL', `Screen / ${name}`);
  PAGE.Screens.appendChild(s);
  s.resize(SCREEN_W, SCREEN_H);
  s.primaryAxisSizingMode = 'FIXED';
  s.counterAxisSizingMode = 'FIXED';
  s.counterAxisAlignItems = 'CENTER';
  s.clipsContent = true;
  s.paddingTop = 62;
  s.itemSpacing = 16;
  s.fills = [paint('color/background/base')];
  s.x = screenX;
  s.y = 0;
  screenX += SCREEN_W + 80;

  const bg = variant(SETS.BlurredBackdrop, `source=${backdrop}`).createInstance();
  s.appendChild(bg);
  bg.layoutPositioning = 'ABSOLUTE';
  bg.x = 0; bg.y = 0;
  if (backdropArt !== undefined) {
    const art = bg.findOne((n) => n.name === 'art');
    if (art) art.fills = [artGradient(backdropArt)];
  }
  if (navTitle) s.appendChild(await text(navTitle, 'title/md', 'color/text/primary', 'nav title'));

  const tabBar = variant(SETS.TabBar, `selected=${tab}`).createInstance();
  s.appendChild(tabBar);
  tabBar.layoutPositioning = 'ABSOLUTE';
  tabBar.x = 16;
  tabBar.y = SCREEN_H - 34 - 62;
  return s;
}
// A content column inside a screen, padded 16 on both sides. Inserted before the tab bar.
// Direction is fixed at creation: switching layoutMode later resets the width to hug.
const block = (s, name, props = {}, direction = 'VERTICAL') => {
  const b = autoLayout(direction, name, Object.assign({ itemSpacing: 16 }, props));
  s.insertChild(s.children.length - 1, b);
  b.layoutSizingHorizontal = 'FILL';
  b.paddingLeft = b.paddingRight = 16;
  return b;
};
const addFill = (parent, node) => { parent.appendChild(node); node.layoutSizingHorizontal = 'FILL'; return node; };

async function buildWeatherScreen() {
  const s = await screen('Weather', 'weather', 'weather', 'Home');
  const hero = block(s, 'hero', { itemSpacing: 4, counterAxisAlignItems: 'CENTER' });
  hero.paddingTop = 24;
  hero.appendChild(icon('cloudRain', 'color/text/primary', 64));
  hero.appendChild(await text('22°', 'display/xl'));
  hero.appendChild(await text('비', 'title/md'));
  hero.appendChild(await text('서울', 'body/sm', 'color/text/secondary'));
  const section = block(s, 'section');
  section.paddingTop = 24;
  addFill(section, setProps(variant(SETS.SectionHeader, 'action=none').createInstance(), { title: '오늘 날씨와 어울리는 선곡 🎧' }));
  const center = trackCard('layout=caption, size=large, state=playing', { title: 'Love on the Brain', subtitle: 'Rihanna' }, 1);
  coverFlow(s, 'carousel', center, 200, 200, [6, 2], 290);
}

// Cover-flow neighbours, projected like the app's CATransform3D (m34 = -1/500,
// rotateY by progress·π/4.5, scale 1 − 0.25·progress, alpha 1 − 0.5·progress).
// Figma has no 3D transforms, so each neighbour is the projected trapezoid.
// The app uses m34 = -1/500 and already peaks at 40°; a flat trapezoid reads flatter than the
// live 3D view, so the Figma approximation uses a stronger perspective.
const PERSPECTIVE = 260;
function coverFlowSide(side, width, height, artIndex, progress) {
  const theta = progress * (Math.PI / 4.5);
  const scale = 1 - progress * 0.25;
  const a = (width * scale) / 2;
  const b = (height * scale) / 2;
  const z = a * Math.sin(theta);
  const near = 1 / (1 - z / PERSPECTIVE);
  const far = 1 / (1 + z / PERSPECTIVE);
  const xNear = a * Math.cos(theta) * near;
  const xFar = a * Math.cos(theta) * far;
  const w = xNear + xFar;
  const tall = 2 * b * near;
  const shortTop = b * near - b * far;
  const shortBottom = b * near + b * far;
  // App rule: left neighbours turn their inner (right) edge away, right neighbours mirror it.
  const points = side === 'left'
    ? [[0, 0], [w, shortTop], [w, shortBottom], [0, tall]]
    : [[0, shortTop], [w, 0], [w, tall], [0, shortBottom]];
  const v = figma.createVector();
  v.name = `cover ${side}`;
  v.vectorPaths = [{ windingRule: 'NONZERO', data: `M ${points.map((p) => p.map((n) => n.toFixed(2)).join(' ')).join(' L ')} Z` }];
  v.fills = [artGradient(artIndex)];
  v.cornerRadius = 14;
  v.opacity = 1 - progress * 0.5;
  return v;
}
// Places `center` (an instance) with projected neighbours inside a full-width frame.
function coverFlow(s, name, center, artWidth, artHeight, [leftArt, rightArt], frameHeight, gap = 30) {
  const frame = figma.createFrame();
  frame.name = name;
  frame.fills = [];
  frame.clipsContent = false;
  s.insertChild(s.children.length - 1, frame);
  frame.layoutSizingHorizontal = 'FILL';
  frame.resize(SCREEN_W, frameHeight);
  const centerX = (SCREEN_W - center.width) / 2;
  const progress = Math.min((artWidth + gap) / (SCREEN_W / 2), 1);
  const left = coverFlowSide('left', artWidth, artHeight, leftArt, progress);
  const right = coverFlowSide('right', artWidth, artHeight, rightArt, progress);
  frame.appendChild(left);
  frame.appendChild(right);
  frame.appendChild(center);
  const artCenterY = artHeight / 2;
  left.x = centerX - left.width - gap;
  left.y = artCenterY - left.height / 2;
  right.x = centerX + center.width + gap;
  right.y = artCenterY - right.height / 2;
  center.x = centerX;
  center.y = 0;
  return frame;
}

async function buildChartScreen() {
  const s = await screen('Chart', 'image', 'chart', 'Chart', 7);
  const head = block(s, 'header', { itemSpacing: 4 });
  head.appendChild(await text('GLOBAL MOMENTUM', 'label/sm', 'color/text/secondary'));
  head.appendChild(await text('지금 가장 뜨거운\n트랙과 아티스트', 'headline/md'));
  const seg = block(s, 'segmented');
  addFill(seg, variant(SETS.SegmentedControl, 'content=icon').createInstance());
  // Initial state: the podium sits centred in the space above the tab bar; ranks 4+ appear
  // only after scrolling (see "Chart · scrolled").
  const stage = block(s, 'stage', { primaryAxisAlignItems: 'CENTER', counterAxisAlignItems: 'CENTER' });
  stage.layoutGrow = 1;
  stage.paddingBottom = 34 + 62;
  const podium = autoLayout('HORIZONTAL', 'podium', { primaryAxisAlignItems: 'CENTER', counterAxisAlignItems: 'MAX', itemSpacing: 10 });
  stage.appendChild(podium);
  for (const [rank, name, art] of [['2', 'Olivia Rodrigo', 3], ['1', 'Ariana Grande', 7], ['3', 'The Weeknd', 5]]) {
    const p = setProps(variant(SETS.PodiumCard, `rank=${rank}`).createInstance(), { name });
    const a = p.findOne((n) => n.name === 'artwork');
    if (a) a.fills = [artGradient(art)];
    podium.appendChild(p);
  }
}

// Same screen after scrolling: header and segmented control stay pinned, the podium has
// scrolled away and ranks continue under them.
async function buildChartScrolledScreen() {
  const s = await screen('Chart · scrolled', 'image', 'chart', 'Chart', 7);
  const head = block(s, 'header', { itemSpacing: 4 });
  head.appendChild(await text('GLOBAL MOMENTUM', 'label/sm', 'color/text/secondary'));
  head.appendChild(await text('지금 가장 뜨거운\n트랙과 아티스트', 'headline/md'));
  const seg = block(s, 'segmented');
  addFill(seg, variant(SETS.SegmentedControl, 'content=icon').createInstance());
  const list = block(s, 'list', { itemSpacing: 8 });
  const rows = [
    ['Beauty and a Beat', 'Justin Bieber', '4', 'down', 1], ['Fame Is a Gun', 'Addison Rae', '5', 'down', 2],
    ['Girl Like Me', 'PinkPantheress', '6', 'up', 4], ['The Less I Know the Better', 'Tame Impala', '7', 'up', 5],
    ['Creep', 'Radiohead', '8', 'down', 7], ['cigarette smoke', 'Olivia Rodrigo', '9', 'up', 6],
    ['505', 'Arctic Monkeys', '10', 'flat', 3],
  ];
  for (const [title, artist, rank, trend, art] of rows) {
    const row = trackRow('compact', 'default', { title, subtitle: artist, rank: true, trend: true, trailing: false }, art);
    row.findOne((n) => n.name === 'rank').findOne((n) => n.type === 'TEXT').characters = rank;
    const t = row.findOne((n) => n.name === 'trend');
    if (t) t.swapComponent(variant(SETS.TrendIndicator, `trend=${trend}`));
    addFill(list, row);
  }
}

async function buildSearchScreen() {
  const s = await screen('Search', 'dark', 'search', null);
  const bar = block(s, 'search bar', {}, 'HORIZONTAL');
  bar.itemSpacing = 8;
  bar.counterAxisAlignItems = 'CENTER';
  bar.paddingTop = 8;
  const field = setProps(variant(SETS.SearchField, 'state=filled').createInstance(), {});
  bar.appendChild(field);
  field.layoutSizingHorizontal = 'FILL';
  const fieldText = field.findOne((n) => n.name === 'text');
  if (fieldText) fieldText.characters = 'Slowdive';
  bar.appendChild(iconButton('close'));
  const content = block(s, 'results', { itemSpacing: 8 });
  content.appendChild(await text('Discover', 'display/lg'));
  const rows = [['Alison', 'Slowdive', 'playing', 4], ['When the Sun Hits', 'Slowdive', 'default', 7], ['Sugar for the Pill', 'Slowdive', 'saved', 3], ['40 Days', 'Slowdive', 'default', 6]];
  for (const [title, artist, state, art] of rows) addFill(content, trackRow('regular', state, { title, subtitle: artist }, art));
}

async function buildDiggingScreen() {
  const s = await screen('Digging', 'image', 'search', null, 4);
  const head = block(s, 'header', { itemSpacing: 8 });
  head.appendChild(iconButton('back'));
  head.appendChild(await text('Digging', 'display/lg'));
  const seed = block(s, 'seed', { counterAxisAlignItems: 'CENTER' });
  seed.appendChild(trackCard('layout=overlay, size=large, state=playing', { title: 'Alison', subtitle: 'Slowdive' }, 4));
  const center = trackCard('layout=overlay, size=medium, state=default', { title: 'Cherry-Coloured Funk', subtitle: 'Cocteau Twins' }, 5);
  coverFlow(s, 'similar tracks', center, 220, 260, [7, 3], 270);
}

async function buildArchiveScreen() {
  const s = await screen('Archive', 'dark', 'archive', '나의 보관함');
  const header = block(s, 'header', {}, 'HORIZONTAL');
  header.counterAxisAlignItems = 'CENTER';
  header.itemSpacing = 8;
  header.paddingTop = 12;
  const title = await text('Archive', 'display/lg');
  header.appendChild(title);
  title.layoutSizingHorizontal = 'FILL';
  title.textAutoResize = 'HEIGHT';
  header.appendChild(iconButton('search'));
  header.appendChild(iconButton('folder'));
  const summary = block(s, 'summary', { itemSpacing: 2 });
  summary.appendChild(await text('총 3 곡을 기록했어요.', 'body/sm', 'color/text/secondary'));
  summary.appendChild(await text('가장 즐겨듣는 장르: R&B', 'label/sm', 'color/text/disabled'));
  const list = block(s, 'recent', { itemSpacing: 10 });
  list.paddingTop = 12;
  addFill(list, setProps(variant(SETS.SectionHeader, 'action=icon').createInstance(), { title: '최근 기록한 음악' }));
  const rows = [['E85', 'Don Toliver', 6], ['Snooze (Acoustic)', 'SZA, Justin Bieber', 3], ['Superpowers', 'Daniel Caesar', 4]];
  for (const [t, a, art] of rows) addFill(list, trackRow('regular', 'default', { title: t, subtitle: a, meta: true, trailing: false }, art));
  const fab = variant(SETS.Button, 'kind=floating, state=default').createInstance();
  s.appendChild(fab);
  fab.layoutPositioning = 'ABSOLUTE';
  fab.x = SCREEN_W - 16 - 56;
  fab.y = SCREEN_H - 34 - 62 - 16 - 56;
}

// Self-check written under the screens so a screenshot carries the evidence.
async function buildReport() {
  const lines = ['Build Report'];
  if (SETS.BlurredBackdrop) {
    for (const c of SETS.BlurredBackdrop.children) {
      lines.push(`${c.name}: fills=[${c.fills.map((f) => f.type).join(',')}] children=${c.children.length} ${c.children.map((k) => `${k.type}(${k.fills.map((f) => `${f.type}@${f.opacity}`).join('/')})`).join(' ')}`);
    }
  }
  for (const s of PAGE.Screens.children.filter((n) => n.name.startsWith('Screen / '))) {
    const bg = s.children[0];
    lines.push(`  bg ${bg.type} visible=${bg.visible} opacity=${bg.opacity} blend=${bg.blendMode} fills=[${bg.fills.map((f) => `${f.type}${f.visible === false ? '(hidden)' : ''}`).join(',')}] screenFills=[${s.fills.map((f) => f.type).join(',')}]`);
    lines.push(`${s.name}: ${s.children.map((k) => `${k.name}@${Math.round(k.y)}h${Math.round(k.height)}`).join('  ')}`);
  }
  if (LOG.length) lines.push(...LOG.map((l) => `ERROR ${l}`));
  const t = await text(lines.join('\n'), 'mono/sm', 'color/text/secondary', 'Build Report');
  PAGE.Screens.appendChild(t);
  t.x = 0;
  t.y = SCREEN_H + 60;
  t.fills = [{ type: 'SOLID', color: { r: 0.15, g: 0.15, b: 0.15 } }];
}

// ---------- main ----------

async function main() {
  await setupPages();
  await setupVariables();
  await setupTextStyles();
  await step('Tokens specimen', buildTokensSpecimen);

  await clearPage(PAGE.Screens);
  await clearPage(PAGE.Components);
  cursorY = 0;
  const builders = [
    ['Icons', buildIcons], ['Artwork', buildArtwork], ['GlassContainer', buildGlassContainer],
    ['RankBadge', buildRankBadge], ['TrendIndicator', buildTrendIndicator], ['Chip', buildChip],
    ['Button', buildButton], ['SearchField', buildSearchField], ['SegmentedControl', buildSegmentedControl],
    ['SectionHeader', buildSectionHeader], ['TrackRow', buildTrackRow], ['TrackCard', buildTrackCard],
    ['PodiumCard', buildPodiumCard], ['EmptyState', buildEmptyState], ['LoadingIndicator', buildLoadingIndicator],
    ['Toast', buildToast], ['BlurredBackdrop', buildBlurredBackdrop], ['TabBar', buildTabBar],
  ];
  for (const [name, fn] of builders) await step(name, fn);

  await figma.setCurrentPageAsync(PAGE.Screens);
  screenX = 0;
  for (const [name, fn] of [['Weather screen', buildWeatherScreen], ['Chart screen', buildChartScreen], ['Chart scrolled screen', buildChartScrolledScreen], ['Search screen', buildSearchScreen], ['Digging screen', buildDiggingScreen], ['Archive screen', buildArchiveScreen]]) {
    await step(name, fn);
  }
  await step('Build report', buildReport);
  figma.viewport.scrollAndZoomIntoView(PAGE.Screens.children);
}

main()
  .then(async () => {
    if (LOG.length) {
      await figma.setCurrentPageAsync(PAGE.Components);
      const log = figma.createText();
      await figma.loadFontAsync({ family: 'Inter', style: 'Regular' });
      log.characters = `Build log (${LOG.length})\n${LOG.join('\n')}`;
      log.name = 'Build Log';
      log.x = -900;
      log.y = 0;
      log.fills = [{ type: 'SOLID', color: { r: 1, g: 0.3, b: 0.3 } }];
      figma.closePlugin(`완료, 오류 ${LOG.length}개 — Components 페이지 왼쪽 "Build Log"를 확인하세요.`);
    } else {
      figma.closePlugin('완료: 변수·컴포넌트·화면을 다시 만들었습니다.');
    }
  })
  .catch((error) => figma.closePlugin(`실패: ${error && error.message ? error.message : error}`));
