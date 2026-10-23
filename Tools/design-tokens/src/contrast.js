// WCAG 2.x contrast ratio between two opaque colors.
// https://www.w3.org/TR/WCAG21/#dfn-contrast-ratio

const HEX6 = /^#[0-9A-Fa-f]{6}$/;

function channelLuminance(byte) {
  const c = byte / 255;
  return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
}

function relativeLuminance(hex) {
  if (!HEX6.test(hex)) {
    throw new Error(`Expected 6-digit hex color, got "${hex}"`);
  }
  const value = parseInt(hex.slice(1), 16);
  const r = channelLuminance((value >> 16) & 0xff);
  const g = channelLuminance((value >> 8) & 0xff);
  const b = channelLuminance(value & 0xff);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrastRatio(hexA, hexB) {
  const [light, dark] = [relativeLuminance(hexA), relativeLuminance(hexB)].sort((a, b) => b - a);
  return (light + 0.05) / (dark + 0.05);
}
