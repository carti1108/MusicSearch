// Semantic tokens every platform relies on. Renaming or removing one in Figma
// must fail the import instead of silently breaking generated code.

const expand = (prefix, names) => names.map((name) => `${prefix}.${name}`);

const TYPOGRAPHY_STYLES = [
  'display.xl', 'display.lg', 'headline.md', 'title.md', 'body.lg', 'body.md', 'body.sm', 'label.md', 'label.sm', 'mono.sm',
  'rank.lg', 'rank.md',
];
const WEATHER_CONDITIONS = ['clear', 'clouds', 'rain', 'thunderstorm', 'snow'];
const TYPOGRAPHY_PROPERTIES = ['fontFamily', 'fontSize', 'lineHeight', 'fontWeight', 'letterSpacing'];

export const REQUIRED_TOKENS = [
  'semantic.color.background.base',
  ...expand('semantic.color.surface', ['base', 'raised', 'overlay']),
  ...expand('semantic.color.text', ['primary', 'secondary', 'disabled', 'onAccent']),
  ...expand('semantic.color.border', ['subtle', 'default']),
  ...expand('semantic.color.accent', ['primary', 'tint']),
  ...expand('semantic.color.tabBar', ['selected', 'normal']),
  ...WEATHER_CONDITIONS.flatMap((condition) => expand(`semantic.color.weather.${condition}`, ['top', 'bottom'])),
  ...expand('semantic.color.status', ['error', 'errorContainer', 'onErrorContainer', 'success']),
  ...expand('semantic.color.trend', ['up', 'down', 'flat']),
  ...expand('semantic.color.rank', ['first', 'second', 'third', 'other']),
  'semantic.color.brand.spotify',
  ...expand('semantic.color.card', ['weak.fill', 'weak.stroke', 'medium.fill', 'medium.stroke', 'shadow']),
  ...expand('semantic.space', ['xxs', 'xs', 'sm', 'md', 'lg', 'xl', 'xxl']),
  ...expand('semantic.radius', ['xs', 'sm', 'md', 'lg', 'xl', 'xxl', 'full']),
  ...expand('semantic.size', ['touchTarget', 'artwork.compact', 'artwork.regular']),
  ...expand('semantic.effect.card', ['weak.blur', 'medium.blur', 'shadow.radius', 'shadow.y']),
  ...TYPOGRAPHY_STYLES.flatMap((style) => expand(`semantic.typography.${style}`, TYPOGRAPHY_PROPERTIES)),
];

const TEXT_BACKGROUNDS = ['background.base', 'surface.base', 'surface.raised', 'surface.overlay'];
const MIN_TEXT_CONTRAST = 4.5;
const pair = (fg, bg) => ({ fg: `semantic.color.${fg}`, bg: `semantic.color.${bg}`, min: MIN_TEXT_CONTRAST });

export const CONTRAST_PAIRS = [
  ...['text.primary', 'text.secondary'].flatMap((fg) => TEXT_BACKGROUNDS.map((bg) => pair(fg, bg))),
  pair('text.onAccent', 'accent.primary'),
  pair('status.error', 'surface.base'),
  pair('status.onErrorContainer', 'status.errorContainer'),
  // Rank numbers carry information (RankBadge spec), so they must stay readable.
  pair('rank.other', 'background.base'),
];
