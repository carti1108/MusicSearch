// MusicSearch DS Builder — Figma development plugin.
// Rebuilds the design-system draft in the "MusicSearch Design System" file so it
// matches the shipped iOS app: sets the color variables from the tables below
// (dark values and their `light/` twins), adds text styles, then regenerates the
// Tokens specimen and the Components / Screens pages in dark and light.
// Run it from the Figma desktop app.
//
// Light mode: the Starter plan allows one mode per collection, so light values are
// separate variables in the `semantic` collection named `light/<dark name>`.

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
  // Neutral grays without the blue cast of gray/*: the black-and-white palette.
  ['color/neutral/50', '#F2F2F2'], ['color/neutral/100', '#EAEAEA'], ['color/neutral/150', '#E2E2E2'],
  ['color/neutral/200', '#D6D6D6'], ['color/neutral/300', '#C4C4C4'], ['color/neutral/400', '#ADADAD'],
  ['color/neutral/500', '#9C9C9C'], ['color/neutral/600', '#575757'], ['color/neutral/700', '#484848'],
  ['color/neutral/800', '#3C3C3C'], ['color/neutral/850', '#2E2E2E'], ['color/neutral/900', '#202020'],
  ['color/neutral/950', '#141414'],
  ['color/black-alpha/a04', '#0000000A'], ['color/black-alpha/a06', '#0000000F'], ['color/black-alpha/a08', '#00000014'],
  ['color/black-alpha/a10', '#0000001A'], ['color/black-alpha/a12', '#0000001F'], ['color/black-alpha/a55', '#0000008C'],
  ['color/red/100', '#FFE5E5'], ['color/red/700', '#B3261E'],
  // Clean-room palette: mist (light), sage (mid grays), carbon (dark), one bronze accent.
  ['color/mist/50', '#F7FAF8'], ['color/mist/100', '#EEF3F0'], ['color/mist/200', '#E3E8E5'], ['color/mist/300', '#D8DEDA'],
  ['color/sage/300', '#A9AFAB'], ['color/sage/400', '#9AA19D'], ['color/sage/500', '#989D9A'], ['color/sage/600', '#575E5A'],
  ['color/carbon/600', '#4A525A'], ['color/carbon/700', '#343B42'], ['color/carbon/800', '#262C32'],
  ['color/carbon/850', '#1D2227'], ['color/carbon/900', '#15191D'], ['color/carbon/950', '#0D0F12'],
  ['color/bronze/light', '#8C7A66'], ['color/bronze/dark', '#C1B3A2'],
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
// Every semantic color: [name, dark primitive, light primitive, scopes].
// Clean-room UI: cool grays plus one bronze accent (accent/tint); other color stays in artwork, brand, status, trend and weather.
const ALL_SCOPES = ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL', 'STROKE_COLOR'];
const FILL_SCOPES = ['FRAME_FILL', 'SHAPE_FILL'];
const TEXT_SCOPES = ['TEXT_FILL', 'SHAPE_FILL'];
const SEMANTIC_COLORS = [
  ['color/accent/primary', 'color/mist/100', 'color/carbon/950', ALL_SCOPES],
  ['color/accent/tint', 'color/bronze/dark', 'color/bronze/light', ALL_SCOPES],
  ['color/background/base', 'color/carbon/950', 'color/mist/100', FILL_SCOPES],
  ['color/surface/base', 'color/carbon/900', 'color/mist/200', FILL_SCOPES],
  ['color/surface/raised', 'color/carbon/850', 'color/mist/50', FILL_SCOPES],
  ['color/surface/overlay', 'color/carbon/800', 'color/mist/300', FILL_SCOPES],
  ['color/border/default', 'color/carbon/700', 'color/sage/500', ['STROKE_COLOR']],
  ['color/border/subtle', 'color/carbon/800', 'color/mist/300', ['STROKE_COLOR']],
  ['color/text/primary', 'color/mist/100', 'color/carbon/950', TEXT_SCOPES],
  ['color/text/secondary', 'color/sage/400', 'color/sage/600', TEXT_SCOPES],
  ['color/text/disabled', 'color/carbon/600', 'color/sage/300', TEXT_SCOPES],
  ['color/text/onAccent', 'color/carbon/950', 'color/mist/100', TEXT_SCOPES],
  ['color/card/weak/fill', 'color/white-alpha/a07', 'color/black-alpha/a04', FILL_SCOPES],
  ['color/card/weak/stroke', 'color/white-alpha/a14', 'color/black-alpha/a08', ['STROKE_COLOR']],
  ['color/card/medium/fill', 'color/white-alpha/a12', 'color/black-alpha/a06', FILL_SCOPES],
  ['color/card/medium/stroke', 'color/white-alpha/a30', 'color/black-alpha/a12', ['STROKE_COLOR']],
  ['color/card/shadow', 'color/black-alpha/a20', 'color/black-alpha/a10', ['EFFECT_COLOR']],
  ['color/tabBar/selected', 'color/mist/100', 'color/carbon/950', TEXT_SCOPES],
  ['color/tabBar/normal', 'color/white-alpha/a60', 'color/black-alpha/a55', TEXT_SCOPES],
  ['color/brand/spotify', 'color/green/spotify', 'color/green/spotify', ALL_SCOPES],
  ['color/status/error', 'color/red/500', 'color/red/700', ALL_SCOPES],
  ['color/status/errorContainer', 'color/red/900', 'color/red/100', FILL_SCOPES],
  ['color/status/onErrorContainer', 'color/red/300', 'color/red/700', TEXT_SCOPES],
  ['color/status/success', 'color/green/500', 'color/green/500', ALL_SCOPES],
  ['color/trend/up', 'color/green/500', 'color/green/500', ALL_SCOPES],
  ['color/trend/down', 'color/red/500', 'color/red/500', ALL_SCOPES],
  ['color/trend/flat', 'color/gray/500', 'color/gray/500', ALL_SCOPES],
  ...WEATHER.flatMap((w) => [
    [`color/weather/${w}/top`, `color/weather/${w}-top`, `color/weather/${w}-top`, FILL_SCOPES],
    [`color/weather/${w}/bottom`, `color/weather/${w}-bottom`, `color/weather/${w}-bottom`, FILL_SCOPES],
  ]),
];
const LIGHT_PREFIX = 'light/';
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
// Theme being drawn. In light, color variables resolve to their `light/` twins.
let THEME = 'dark';
const themed = (name) => (THEME === 'light' && name.startsWith('color/') ? `${LIGHT_PREFIX}${name}` : name);
const V = (name) => {
  const v = findVar('semantic', themed(name));
  if (!v) throw new Error(`semantic 변수 없음: ${themed(name)}`);
  return v;
};
// Draws with dark variables regardless of THEME (e.g. text over artwork).
const asDark = async (fn) => {
  const saved = THEME;
  THEME = 'dark';
  try { return await fn(); } finally { THEME = saved; }
};

// Creates the variable when missing and always writes the value from this file:
// the tables above are the source for color values.
function ensureVariable(collection, name, type, value, scopes, iosSyntax) {
  let v = findVar(collection, name);
  if (!v) {
    v = figma.variables.createVariable(name, COL[collection], type);
    ALL.push(v);
  }
  v.setValueForMode(COL[collection].modes[0].modeId, value);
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
  const alias = (target) => {
    const v = findVar('primitive', target);
    if (!v) throw new Error(`primitive 변수 없음: ${target}`);
    return { type: 'VARIABLE_ALIAS', id: v.id };
  };
  for (const [name, dark, light, scopes] of SEMANTIC_COLORS) {
    const ios = `DSColor.${camel(name.split('/').slice(1))}`;
    ensureVariable('semantic', name, 'COLOR', alias(dark), scopes, ios);
    ensureVariable('semantic', `${LIGHT_PREFIX}${name}`, 'COLOR', alias(light), scopes);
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
// Light components sit in a second column to the right of the dark ones.
const LIGHT_COLUMN_X = 1600;
const columnX = () => (THEME === 'light' ? LIGHT_COLUMN_X : 0);
const themeName = (name) => (THEME === 'light' ? `${name} (light)` : name);
function place(node) {
  node.x = columnX();
  node.y = cursorY;
  cursorY += node.height + 96;
}
function makeSet(name, comps, description, wrapWidth = SET_WIDTH) {
  const set = figma.combineAsVariants(comps, PAGE.Components);
  set.name = themeName(name);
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
  stack: [FILL, '<rect x="3" y="8" width="18" height="13" rx="2.5"/><rect x="5.5" y="4.5" width="13" height="2" rx="1"/><rect x="8" y="1.5" width="8" height="2" rx="1"/>'],
  map: [FILL, '<path d="M2 6.5l6.5-3 7 3 6.5-3v14l-6.5 3-7-3-6.5 3z"/>'],
  list: [STROKE, '<path d="M9 6h11M9 12h11M9 18h11"/><circle cx="4.5" cy="6" r="1"/><circle cx="4.5" cy="12" r="1"/><circle cx="4.5" cy="18" r="1"/>'],
  grid: [STROKE, [3.5, 9.75, 16].flatMap((y) => [3.5, 9.75, 16].map((x) => `<rect x="${x}" y="${y}" width="4.5" height="4.5" rx="1"/>`)).join('')],
  star: [FILL, '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>'],
  bookmark: [FILL, '<path d="M6 3h12v18l-6-4.2L6 21z"/>'],
  more: [FILL, '<circle cx="5" cy="12" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="19" cy="12" r="1.8"/>'],
  note: [STROKE, '<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>'],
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
  const frame = autoLayout('HORIZONTAL', themeName('Icons'), { itemSpacing: 24 });
  PAGE.Components.appendChild(frame);
  pad(frame, 'space/lg', 'space/lg');
  frame.fills = [paint('color/surface/base')];
  frame.cornerRadius = 24;
  for (const [name, [attrs, body]] of Object.entries(ICONS)) {
    const svg = figma.createNodeFromSvg(`<svg width="24" height="24" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><g ${attrs}>${body}</g></svg>`);
    const c = figma.createComponent();
    c.name = themeName(`Icon/${name}`);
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
  // Always recolor: the master was drawn in the current theme, but asDark() may differ.
  recolor(i, colorVar);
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

// Labels and the selected segment as the screens use them.
const SEGMENTS = { 2: [['전체 맵', '내 주변만'], 0], 3: [['전체', '앨범', '곡'], 0], 4: [['발매연도', '청취연도', '장르별', '별점별'], 2] };
async function buildSegmentedControl() {
  const comps = [];
  for (const [count, [items, selectedIndex]] of Object.entries(SEGMENTS)) {
    const c = component(`segments=${count}`, 'HORIZONTAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.resize(361, 36);
    card(c, 'weak');
    radius(c, 'radius/full');
    c.paddingLeft = c.paddingRight = c.paddingTop = c.paddingBottom = 3;
    for (const [i, item] of items.entries()) {
      const seg = autoLayout('HORIZONTAL', `segment ${i + 1}`, { primaryAxisAlignItems: 'CENTER', counterAxisAlignItems: 'CENTER' });
      c.appendChild(seg);
      seg.layoutSizingHorizontal = 'FILL';
      seg.paddingTop = seg.paddingBottom = 5;
      radius(seg, 'radius/full');
      const selected = i === selectedIndex;
      if (selected) seg.fills = [paint('color/accent/primary')];
      const fg = selected ? 'color/text/onAccent' : 'color/text/secondary';
      seg.appendChild(await text(item, 'label/md', fg, 'label'));
    }
    comps.push(c);
  }
  SETS.SegmentedControl = makeSet('SegmentedControl', comps, 'iOS system segmented control with the app styling (accent selected segment, UISegmentedControl+DSStyle). segments=2 map scope, 3 filter kind, 4 smart folder grouping. Spec: Docs/design-system/components/SegmentedControl.md');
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
          // Text over artwork stays light-on-dark in both themes (literal black scrim above).
          await asDark(async () => {
            textBlock.appendChild(await text('Alison', size === 'large' ? 'headline/md' : 'title/md', 'color/text/primary', 'title'));
            textBlock.appendChild(await text('Slowdive', 'body/sm', 'color/text/secondary', 'subtitle'));
            if (state !== 'default') {
              const badge = state === 'playing' ? equalizer() : icon('bookmark', 'color/text/primary', 18);
              badge.name = 'state';
              c.appendChild(badge);
              badge.x = w - 30; badge.y = 14;
            }
          });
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
  const set = makeSet('TrackCard', comps, 'Artwork-first card. overlay = title over the artwork with a scrim (archive carousel); caption = title below the artwork. Spec: Docs/design-system/components/TrackCard.md');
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
      // The centred archive item's artwork, enlarged and blurred (archive carousel).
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
    } else if (THEME === 'light') {
      blob(-120, -60, 320, '#D6D6D6', 0.7);
      blob(200, 380, 300, '#E2E2E2', 0.6);
    } else {
      blob(-120, -60, 320, '#3C3C3C', 0.7);
      blob(200, 380, 300, '#2E2E2E', 0.6);
    }
    if (source !== 'weather') {
      // Literal paint: a variable-bound paint lost its opacity and covered the backdrop.
      // Mirrors background/base at DSBlurredBackdrop.overlayOpacity (0.65).
      const overlay = figma.createRectangle();
      overlay.name = 'overlay';
      overlay.resize(W, H);
      overlay.fills = [{ type: 'SOLID', color: THEME === 'light' ? rgb('#F2F2F2') : rgb('#000000'), opacity: 0.65 }];
      c.appendChild(overlay);
    }
    comps.push(c);
  }
  SETS.BlurredBackdrop = makeSet('BlurredBackdrop', comps, 'Full-screen background: blurred artwork (image), weather gradient (bound to color/weather/*), or dark. Solid background.base with Reduce Transparency. Spec: Docs/design-system/components/BlurredBackdrop.md', 1400);
}

const TAB_BAR_W = 220;
async function buildTabBar() {
  // RootViewController: 아카이브 (square.stack.fill) and 지도 (map.fill).
  const TABS = [['archive', 'stack', '아카이브'], ['map', 'map', '지도']];
  const comps = [];
  for (const [selected] of TABS) {
    const c = component(`selected=${selected}`, 'HORIZONTAL');
    c.primaryAxisSizingMode = 'FIXED';
    c.counterAxisSizingMode = 'FIXED';
    c.resize(TAB_BAR_W, 62);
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
  SETS.TabBar = makeSet('System / TabBar', comps, 'Reference only: system UITabBar (floating Liquid Glass) styled by the app with tabBar/selected and tabBar/normal. Not a design-system component to implement.');
}

// ---------- tokens specimen ----------

async function buildTokensSpecimen() {
  await figma.setCurrentPageAsync(PAGE.Tokens);
  const old = PAGE.Tokens.findOne((n) => n.name === themeName('Tokens Specimen'));
  if (old) old.remove();
  const root = autoLayout('VERTICAL', themeName('Tokens Specimen'), { itemSpacing: 40 });
  root.fills = [paint('color/background/base')];
  root.paddingLeft = root.paddingRight = root.paddingTop = root.paddingBottom = 48;
  PAGE.Tokens.appendChild(root);
  root.appendChild(await text(`MusicSearch Design Tokens — ${THEME}`, 'display/lg'));
  root.appendChild(await text(`Semantic layer (collection "semantic"; light values are "light/*" variables). Figma → Tokens Studio → tokens.json → DesignTokens.swift`, 'body/sm', 'color/text/secondary'));
  // Dark names only; paint() maps them to light/* in the light specimen.
  const colorVars = ALL.filter((v) => v.variableCollectionId === COL.semantic.id && v.resolvedType === 'COLOR' && !v.name.startsWith(LIGHT_PREFIX));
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
  const dark = PAGE.Tokens.findOne((n) => n.name === 'Tokens Specimen');
  root.x = THEME === 'light' && dark ? dark.x + dark.width + 120 : 0;
  root.y = 0;
}

// ---------- screens ----------

const SCREEN_W = 393;
const SCREEN_H = 852;
const LIGHT_ROW_Y = SCREEN_H + 160;
let screenX = 0;

async function screen(name, backdrop, tab, navTitle, backdropArt) {
  const s = autoLayout('VERTICAL', themeName(`Screen / ${name}`));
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
  // Light screens form a second row under the dark ones.
  s.y = THEME === 'light' ? LIGHT_ROW_Y : 0;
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
  tabBar.x = (SCREEN_W - TAB_BAR_W) / 2;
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

// ---------- screens: Archive and Map tabs (MusicSearch/Screens/Sources) ----------

// The app's DEBUG seed (MockArchiveSeed). Genres use display names.
const SEED = [
  { title: 'Souvlaki', artist: 'Slowdive', genres: ['Shoegaze', 'Dream Pop'], rating: '4.5', art: 0 },
  { title: 'loveless', artist: 'my bloody valentine', genres: ['Shoegaze'], rating: '5.0', art: 5 },
  { title: 'Heaven or Las Vegas', artist: 'Cocteau Twins', genres: ['Dream Pop'], rating: '4.5', art: 1 },
  { title: 'Bloom', artist: 'Beach House', genres: ['Dream Pop'], rating: '4.0', art: 6 },
  { title: 'In Rainbows', artist: 'Radiohead', genres: ['Art Rock'], rating: '4.5', art: 2 },
  { title: 'Ágætis byrjun', artist: 'Sigur Rós', genres: ['Post-Rock'], rating: '4.0', art: 4 },
  { title: 'Dummy', artist: 'Portishead', genres: ['Trip-Hop'], rating: '4.5', art: 7 },
  { title: 'So Tonight That I Might See', artist: 'Mazzy Star', genres: ['Dream Pop'], rating: '3.5', art: 3 },
  { title: 'PACIFIC', artist: 'Haruomi Hosono, Shigeru Suzuki & Tatsuro Yamashita', genres: ['City Pop'], rating: '4.0', art: 4 },
  { title: 'The Beatles (The White Album)', artist: 'The Beatles', genres: ['Rock'], rating: '4.5', art: 6 },
];
const DREAM_POP = SEED.filter((item) => item.genres.includes('Dream Pop'));
const MEMO = '기타 소리가 안개처럼 번진다';

const textButton = (label, kind) => setProps(variant(SETS.Button, `kind=${kind}, state=default`).createInstance(), { label });
const chip = (label, kind, selected = false) => setProps(variant(SETS.Chip, `kind=${kind}, selected=${selected}`).createInstance(), { label });
const segmented = (count) => variant(SETS.SegmentedControl, `segments=${count}`).createInstance();
const sectionHeader = (title) => setProps(variant(SETS.SectionHeader, 'action=none').createInstance(), { title });

// ScreenHeader: optional leading icon button, headline title, trailing controls. Padding h16 v8.
async function screenHeader(s, title, { leading, trailing = [] } = {}) {
  const h = block(s, 'header', { counterAxisAlignItems: 'CENTER' }, 'HORIZONTAL');
  h.setBoundVariable('itemSpacing', V('space/sm'));
  h.paddingTop = h.paddingBottom = 8;
  if (leading) h.appendChild(iconButton(leading));
  const t = await text(title, 'headline/md', 'color/text/primary', 'title');
  h.appendChild(t);
  fillText(t);
  for (const node of trailing) h.appendChild(node);
  return h;
}

// ArchiveItemRow: DSTrackRow regular with the genre tag and rating.
const archiveRow = (item) => {
  const row = trackRow('regular', 'default', { title: item.title, subtitle: `앨범 · ${item.artist}`, meta: true, trailing: false }, item.art);
  setProps(row.findOne((n) => n.name === 'meta').findOne((n) => n.type === 'INSTANCE'), { label: item.genres[0] });
  row.findOne((n) => n.name === 'ratingValue').characters = item.rating;
  return row;
};
const searchRow = (title, subtitle, art) => trackRow('regular', 'default', { title, subtitle, trailing: false }, art);

async function surfaceTile(parent, name, lines) {
  const c = autoLayout('VERTICAL', name, { itemSpacing: 4 });
  parent.appendChild(c);
  c.layoutSizingHorizontal = 'FILL';
  pad(c, 'space/md', 'space/md');
  c.fills = [paint('color/surface/raised')];
  radius(c, 'radius/lg');
  for (const node of lines) {
    c.appendChild(await node);
    if (node.type === 'TEXT') fillText(node);
  }
  return c;
}

async function dashboard(s) {
  const row = block(s, 'dashboard', {}, 'HORIZONTAL');
  row.setBoundVariable('itemSpacing', V('space/sm'));
  for (const [label, value] of [['총 기록', '10곡'], ['가장 많은 장르', 'Dream Pop']]) {
    await surfaceTile(row, label, [
      await text(label, 'label/md', 'color/text/secondary', 'label'),
      await text(value, 'title/md', 'color/text/primary', 'value'),
    ]);
  }
}

async function archiveHome(s, modeIcon) {
  await screenHeader(s, '아카이브', { trailing: [iconButton(modeIcon), iconButton('search'), iconButton('filter'), iconButton('folder')] });
  await dashboard(s);
}

function floatingButton(s) {
  const fab = variant(SETS.Button, 'kind=floating, state=default').createInstance();
  s.appendChild(fab);
  fab.layoutPositioning = 'ABSOLUTE';
  fab.x = SCREEN_W - 24 - 56;
  fab.y = SCREEN_H - 34 - 62 - 16 - 56;
}

const spacer = (s) => { const b = block(s, 'spacer'); b.layoutGrow = 1; return b; };

async function drawArchiveCarousel(s) {
  await archiveHome(s, 'stack');
  spacer(s);
  const [centered, left, right] = [SEED[0], SEED[1], SEED[2]];
  const center = trackCard('layout=overlay, size=medium, state=default', { title: centered.title, subtitle: centered.artist }, centered.art);
  coverFlow(s, 'carousel', center, 220, 260, [left.art, right.art], 260, 0);
  const detail = block(s, 'detail', { counterAxisAlignItems: 'CENTER', itemSpacing: 8 });
  detail.appendChild(await text(`★ ${centered.rating}`, 'label/md', 'color/accent/tint', 'rating'));
  const chips = autoLayout('HORIZONTAL', 'genres', { itemSpacing: 8 });
  detail.appendChild(chips);
  for (const g of centered.genres) chips.appendChild(chip(g, 'filter'));
  spacer(s);
  floatingButton(s);
}

async function buildArchiveCarouselScreen() {
  const s = await screen('Archive · Carousel', 'image', 'archive', null, SEED[0].art);
  s.paddingBottom = 34 + 62 + 16;
  await drawArchiveCarousel(s);
}

async function buildArchiveListScreen() {
  const s = await screen('Archive · List', 'dark', 'archive', null);
  await archiveHome(s, 'list');
  const list = block(s, 'list', { itemSpacing: 8 });
  for (const item of SEED.slice(0, 7)) addFill(list, archiveRow(item));
  floatingButton(s);
}

// 앨범 벽: 3 fixed columns, column gap 12, row gap 16, tile = (393 - 32 - 24) / 3.
async function buildArchiveGridScreen() {
  const s = await screen('Archive · Grid', 'dark', 'archive', null);
  await archiveHome(s, 'grid');
  const side = (SCREEN_W - 32 - 24) / 3;
  const grid = block(s, 'grid', { itemSpacing: 16 });
  grid.paddingTop = 12;
  for (let r = 0; r < SEED.length; r += 3) {
    const row = autoLayout('HORIZONTAL', `row ${r / 3 + 1}`, { itemSpacing: 12 });
    grid.appendChild(row);
    for (const item of SEED.slice(r, r + 3)) {
      const tile = autoLayout('VERTICAL', item.title, { itemSpacing: 4 });
      row.appendChild(tile);
      tile.counterAxisSizingMode = 'FIXED';
      tile.resize(side, tile.height);
      tile.appendChild(artwork('large', item.art, side));
      for (const [chars, style, color] of [[item.title, 'label/md', 'color/text/primary'], [item.artist, 'label/sm', 'color/text/secondary']]) {
        const t = await text(chars, style, color);
        tile.appendChild(t);
        fillText(t);
      }
    }
  }
  floatingButton(s);
}

// iOS switch and slider knob: white in both themes, like the system controls.
const knob = (size) => {
  const k = figma.createEllipse();
  k.name = 'knob';
  k.resize(size, size);
  k.fills = [{ type: 'SOLID', color: { r: 1, g: 1, b: 1 } }];
  k.strokes = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 }, opacity: 0.08 }];
  k.effects = [{ type: 'DROP_SHADOW', color: { r: 0, g: 0, b: 0, a: 0.2 }, offset: { x: 0, y: 2 }, radius: 6, spread: 0, visible: true, blendMode: 'NORMAL' }];
  return k;
};
// iOS switch tinted with accent/tint.
const toggle = (on) => {
  const t = figma.createFrame();
  t.name = on ? 'toggle on' : 'toggle off';
  t.resize(51, 31);
  t.cornerRadius = 15.5;
  t.fills = [paint(on ? 'color/accent/tint' : 'color/surface/overlay')];
  const k = knob(27);
  t.appendChild(k);
  k.x = on ? 22 : 2;
  k.y = 2;
  return t;
};

async function progressionToggles(parent, onStates) {
  const titles = ['인트로가 좋음', '중반까지 좋음', '끝까지 좋음'];
  for (const [i, title] of titles.entries()) {
    const row = autoLayout('HORIZONTAL', title, { counterAxisAlignItems: 'CENTER' });
    parent.appendChild(row);
    row.layoutSizingHorizontal = 'FILL';
    const t = await text(title, 'body/md', 'color/text/primary', 'label');
    row.appendChild(t);
    fillText(t);
    row.appendChild(toggle(onStates[i]));
  }
}

// A sheet with a visible grabber over the dimmed screen. Returns the content column.
function sheet(s, top) {
  const dim = figma.createRectangle();
  dim.name = 'dim';
  dim.resize(SCREEN_W, SCREEN_H);
  dim.fills = [{ type: 'SOLID', color: { r: 0, g: 0, b: 0 }, opacity: 0.4 }];
  s.appendChild(dim);
  dim.layoutPositioning = 'ABSOLUTE';
  dim.x = 0; dim.y = 0;
  const panel = autoLayout('VERTICAL', 'sheet', { itemSpacing: 24 });
  s.appendChild(panel);
  panel.layoutPositioning = 'ABSOLUTE';
  panel.primaryAxisSizingMode = 'FIXED';
  panel.counterAxisSizingMode = 'FIXED';
  panel.resize(SCREEN_W, SCREEN_H - top);
  panel.x = 0; panel.y = top;
  panel.fills = [paint('color/surface/base')];
  panel.topLeftRadius = panel.topRightRadius = 24;
  panel.clipsContent = true;
  panel.paddingTop = 24;
  panel.paddingLeft = panel.paddingRight = panel.paddingBottom = 24;
  const grabber = figma.createRectangle();
  grabber.name = 'grabber';
  grabber.resize(36, 5);
  grabber.cornerRadius = 2.5;
  grabber.fills = [paint('color/text/disabled')];
  panel.appendChild(grabber);
  grabber.layoutPositioning = 'ABSOLUTE';
  grabber.x = (SCREEN_W - 36) / 2;
  grabber.y = 6;
  return panel;
}

// A labelled column inside a sheet (label/md secondary over the content, spacing 8).
async function sheetSection(parent, label, { header = false } = {}) {
  const c = autoLayout('VERTICAL', label, { itemSpacing: 8 });
  parent.appendChild(c);
  c.layoutSizingHorizontal = 'FILL';
  if (header) addFill(c, sectionHeader(label));
  else c.appendChild(await text(label, 'label/md', 'color/text/secondary', 'label'));
  return c;
}

// Wrapping needs a fixed width, so the row fills its parent before wrap is turned on.
const wrapRow = (parent, name) => {
  const row = addFill(parent, autoLayout('HORIZONTAL', name, { itemSpacing: 8 }));
  row.layoutWrap = 'WRAP';
  row.counterAxisSpacing = 8;
  return row;
};

async function buildFilterSheetScreen() {
  const s = await screen('Archive · Filter', 'image', 'archive', null, SEED[0].art);
  s.paddingBottom = 34 + 62 + 16;
  await drawArchiveCarousel(s);
  const panel = sheet(s, 300);
  const kind = await sheetSection(panel, '종류', { header: true });
  addFill(kind, segmented(3));
  const genres = await sheetSection(panel, '세부장르', { header: true });
  const chips = wrapRow(genres, 'chips');
  for (const [i, g] of ['Shoegaze', 'Dream Pop', 'Art Rock', 'Post-Rock', 'Trip-Hop', 'City Pop', 'Rock'].entries()) chips.appendChild(chip(g, 'filter', i === 0));
  const progression = await sheetSection(panel, '곡 전개 평가', { header: true });
  await progressionToggles(progression, [true, false, false]);
  panel.appendChild(textButton('초기화', 'secondary'));
}

async function inputBox(parent, value, color = 'color/text/primary', height) {
  const box = autoLayout('HORIZONTAL', 'field', {});
  parent.appendChild(box);
  box.layoutSizingHorizontal = 'FILL';
  box.paddingLeft = box.paddingRight = box.paddingTop = box.paddingBottom = 12;
  box.fills = [paint('color/surface/raised')];
  radius(box, 'radius/md');
  if (height) { box.counterAxisSizingMode = 'FIXED'; box.resize(box.width, height); }
  const t = await text(value, 'body/md', color, 'value');
  box.appendChild(t);
  fillText(t, height ? 4 : 1);
  return box;
}

function slider(parent, fraction) {
  const row = autoLayout('HORIZONTAL', 'slider', { counterAxisAlignItems: 'CENTER' });
  parent.appendChild(row);
  row.layoutSizingHorizontal = 'FILL';
  const filled = figma.createRectangle();
  filled.name = 'value';
  filled.resize(Math.round((SCREEN_W - 48 - 28) * fraction), 4);
  filled.cornerRadius = 2;
  filled.fills = [paint('color/accent/tint')];
  row.appendChild(filled);
  row.appendChild(knob(28));
  const rest = figma.createRectangle();
  rest.name = 'track';
  rest.resize(10, 4);
  rest.cornerRadius = 2;
  rest.fills = [paint('color/surface/overlay')];
  row.appendChild(rest);
  rest.layoutGrow = 1;
}

async function drawSearch(s) {
  await screenHeader(s, '곡·앨범 검색', { leading: 'back', trailing: [textButton('직접 입력', 'secondary')] });
  const bar = block(s, 'search field');
  const field = variant(SETS.SearchField, 'state=filled').createInstance();
  addFill(bar, field);
  field.findOne((n) => n.name === 'text').characters = 'Slowdive';
  const results = block(s, 'results', { itemSpacing: 8 });
  addFill(results, sectionHeader('곡'));
  for (const [title, art] of [['Alison', 0], ['When the Sun Hits', 0], ['40 Days', 0]]) addFill(results, searchRow(title, 'Slowdive · Souvlaki', art));
  addFill(results, sectionHeader('앨범'));
  for (const [title, art] of [['Souvlaki', 0], ['Pygmalion', 7], ['Just for a Day', 3]]) addFill(results, searchRow(title, '앨범 · Slowdive', art));
}

async function buildSearchScreen() {
  const s = await screen('Search', 'dark', 'archive', null);
  await drawSearch(s);
}

async function buildEditorSheetScreen() {
  const s = await screen('Archive Editor', 'dark', 'archive', null);
  await drawSearch(s);
  const panel = sheet(s, 54);
  const header = autoLayout('HORIZONTAL', 'header', { counterAxisAlignItems: 'CENTER' });
  panel.appendChild(header);
  header.layoutSizingHorizontal = 'FILL';
  header.setBoundVariable('itemSpacing', V('space/sm'));
  header.appendChild(iconButton('close'));
  const title = await text('새 기록 추가', 'headline/md', 'color/text/primary', 'title');
  header.appendChild(title);
  fillText(title);
  header.appendChild(textButton('저장', 'primary'));
  await inputBox(await sheetSection(panel, '제목'), 'Souvlaki');
  await inputBox(await sheetSection(panel, '아티스트'), 'Slowdive');
  const genres = await sheetSection(panel, '세부장르');
  const selected = wrapRow(genres, 'selected');
  for (const g of ['Shoegaze', 'Dream Pop']) selected.appendChild(chip(g, 'input'));
  await inputBox(genres, '세부장르 추가', 'color/text/secondary');
  const candidates = wrapRow(genres, 'candidates');
  for (const g of ['Slowcore', 'Ethereal Wave', 'Noise Pop']) candidates.appendChild(chip(`+ ${g}`, 'filter'));
  slider(await sheetSection(panel, '평점 4.5'), 0.875);
  await progressionToggles(await sheetSection(panel, '곡 전개 평가'), [true, true, false]);
  const date = await sheetSection(panel, '들은 날');
  const pill = autoLayout('HORIZONTAL', 'date', {});
  date.appendChild(pill);
  pill.paddingLeft = pill.paddingRight = 12;
  pill.paddingTop = pill.paddingBottom = 6;
  pill.fills = [paint('color/surface/overlay')];
  radius(pill, 'radius/sm');
  pill.appendChild(await text('2026. 12. 8.', 'body/md'));
  await inputBox(await sheetSection(panel, `메모 (${MEMO.length}/500)`), MEMO, 'color/text/primary', 100);
}

async function buildFoldersScreen() {
  const s = await screen('Smart Folders', 'dark', 'archive', null);
  await screenHeader(s, '스마트 폴더', { leading: 'back' });
  addFill(block(s, 'grouping'), segmented(4));
  const counts = [['Dream Pop', 4], ['Shoegaze', 2], ['Art Rock', 1], ['Post-Rock', 1], ['Trip-Hop', 1], ['City Pop', 1], ['Rock', 1]];
  const grid = block(s, 'folders', { itemSpacing: 12 });
  for (let r = 0; r < counts.length; r += 2) {
    const row = autoLayout('HORIZONTAL', `row ${r / 2 + 1}`, { itemSpacing: 12 });
    addFill(grid, row);
    for (const [name, count] of counts.slice(r, r + 2)) {
      await surfaceTile(row, name, [
        icon('folder', 'color/accent/tint', 20),
        await text(name, 'title/md', 'color/text/primary', 'title'),
        await text(`${count}곡`, 'body/sm', 'color/text/secondary', 'subtitle'),
      ]);
    }
    if (row.children.length === 1) { const empty = autoLayout('VERTICAL', 'empty'); row.appendChild(empty); empty.layoutSizingHorizontal = 'FILL'; }
  }
}

async function buildFolderDetailScreen() {
  const s = await screen('Folder Detail', 'dark', 'archive', null);
  await screenHeader(s, 'Dream Pop', { leading: 'back', trailing: [textButton('내보내기', 'secondary')] });
  const list = block(s, 'list', { itemSpacing: 8 });
  for (const item of DREAM_POP) addFill(list, archiveRow(item));
}

// Genre map (MAP-001): typography on a 2D plane. Mine = 1+ records, sized 1 / 2–4 / 5+;
// near = unexplored and linked to mine; far = the rest. Positions are illustrative, not REC-001 output.
const MAP_TIER = {
  mine1: ['title/md', 'color/text/primary'], mine2: ['headline/md', 'color/text/primary'], mine3: ['display/lg', 'color/text/primary'],
  near: ['body/md', 'color/text/secondary'], far: ['body/sm', 'color/text/disabled'],
};
const MAP_GENRES = [
  ['Dream Pop', 'mine2', 130, 250], ['Shoegaze', 'mine2', 40, 190], ['Post-Rock', 'mine1', 230, 330], ['Trip-Hop', 'mine1', 60, 400],
  ['Art Rock', 'mine1', 250, 150], ['City Pop', 'mine1', 290, 470], ['Rock', 'mine1', 200, 70],
  ['Ethereal Wave', 'near', 210, 205], ['Slowcore', 'near', 20, 290], ['Noise Pop', 'near', 170, 168], ['Neo-Psychedelia', 'near', 10, 140],
  ['Post-Punk', 'near', 120, 100], ['Downtempo', 'near', 40, 450], ['Ambient Pop', 'near', 120, 300], ['Math Rock', 'near', 270, 380],
  ['Shibuya-kei', 'near', 180, 520], ['Krautrock', 'near', 300, 260], ['Synth-pop', 'near', 310, 520],
  ['Trap', 'far', 330, 30], ['Drill', 'far', 20, 30], ['K-pop', 'far', 250, 20], ['Hard Bop', 'far', 320, 110],
  ['Bossa Nova', 'far', 290, 580], ['Gospel', 'far', 20, 560], ['Death Metal', 'far', 110, 600], ['House', 'far', 60, 510],
  ['Techno', 'far', 230, 430], ['Reggaeton', 'far', -20, 640], ['Grime', 'far', 360, 420], ['Bluegrass', 'far', 160, 650],
];

async function drawMap(s) {
  await screenHeader(s, '지도');
  addFill(block(s, 'scope'), segmented(2));
  const plane = figma.createFrame();
  plane.name = 'plane';
  plane.fills = [];
  plane.clipsContent = true;
  s.insertChild(s.children.length - 1, plane);
  plane.layoutSizingHorizontal = 'FILL';
  plane.layoutGrow = 1;
  for (const [name, tier, x, y] of MAP_GENRES) {
    const [style, color] = MAP_TIER[tier];
    const t = await text(name, style, color, `${tier} / ${name}`);
    plane.appendChild(t);
    t.x = x; t.y = y;
  }
}

async function buildMapScreen() {
  const s = await screen('Map', 'dark', 'map', null);
  await drawMap(s);
}

async function sheetTitle(panel, title, caption) {
  const head = autoLayout('VERTICAL', 'title', { itemSpacing: 4 });
  panel.appendChild(head);
  head.appendChild(await text(title, 'headline/md'));
  head.appendChild(await text(caption, 'label/md', 'color/text/secondary'));
}

async function buildMapMineSheetScreen() {
  const s = await screen('Map · Mine Sheet', 'dark', 'map', null);
  await drawMap(s);
  const panel = sheet(s, 400);
  await sheetTitle(panel, 'Dream Pop', `내 영역 · 기록 ${DREAM_POP.length}곡`);
  addFill(await sheetSection(panel, '대표작'), archiveRow(SEED[0]));
  const memo = await sheetSection(panel, '최근 메모');
  const t = await text(MEMO, 'body/md');
  memo.appendChild(t);
  fillText(t, 3);
  addFill(panel, textButton('아카이브에서 보기', 'primary'));
}

async function buildMapUnexploredSheetScreen() {
  const s = await screen('Map · Unexplored Sheet', 'dark', 'map', null);
  await drawMap(s);
  const panel = sheet(s, 460);
  await sheetTitle(panel, 'Slowcore', '인접 미개척');
  for (const [label, names] of [['연결된 내 세부장르', ['Dream Pop', 'Shoegaze']], ['공유 계보', ['Indie Rock']]]) {
    const row = wrapRow(await sheetSection(panel, label), 'chips');
    for (const n of names) row.appendChild(chip(n, 'tag'));
  }
  addFill(panel, textButton('크레이트 열기', 'primary'));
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
  t.y = LIGHT_ROW_Y + SCREEN_H + 60;
  t.fills = [{ type: 'SOLID', color: { r: 0.15, g: 0.15, b: 0.15 } }];
}

// ---------- main ----------

async function main() {
  await setupPages();
  await setupVariables();
  await setupTextStyles();
  await clearPage(PAGE.Screens);
  await clearPage(PAGE.Components);
  for (const theme of ['dark', 'light']) {
    THEME = theme;
    await buildTheme();
  }
  THEME = 'dark';
  await figma.setCurrentPageAsync(PAGE.Screens);
  await step('Build report', buildReport);
  figma.viewport.scrollAndZoomIntoView(PAGE.Screens.children);
}

// Draws the specimen, components and screens with the current THEME.
async function buildTheme() {
  await step(`Tokens specimen (${THEME})`, buildTokensSpecimen);
  await figma.setCurrentPageAsync(PAGE.Components);
  cursorY = 0;
  const builders = [
    ['Icons', buildIcons], ['Artwork', buildArtwork], ['GlassContainer', buildGlassContainer],
    ['RankBadge', buildRankBadge], ['TrendIndicator', buildTrendIndicator], ['Chip', buildChip],
    ['Button', buildButton], ['SearchField', buildSearchField], ['SegmentedControl', buildSegmentedControl],
    ['SectionHeader', buildSectionHeader], ['TrackRow', buildTrackRow], ['TrackCard', buildTrackCard],
    ['PodiumCard', buildPodiumCard], ['EmptyState', buildEmptyState], ['LoadingIndicator', buildLoadingIndicator],
    ['Toast', buildToast], ['BlurredBackdrop', buildBlurredBackdrop], ['TabBar', buildTabBar],
  ];
  for (const [name, fn] of builders) await step(`${name} (${THEME})`, fn);

  await figma.setCurrentPageAsync(PAGE.Screens);
  screenX = 0;
  const screens = [
    ['Archive carousel', buildArchiveCarouselScreen], ['Archive list', buildArchiveListScreen], ['Archive grid', buildArchiveGridScreen],
    ['Filter sheet', buildFilterSheetScreen], ['Search', buildSearchScreen], ['Editor sheet', buildEditorSheetScreen],
    ['Smart folders', buildFoldersScreen], ['Folder detail', buildFolderDetailScreen],
    ['Map', buildMapScreen], ['Map mine sheet', buildMapMineSheetScreen], ['Map unexplored sheet', buildMapUnexploredSheetScreen],
  ];
  for (const [name, fn] of screens) {
    await step(`${name} (${THEME})`, fn);
  }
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
