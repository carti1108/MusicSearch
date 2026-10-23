// Token path segments → lowerCamelCase Swift identifier.
// Hyphens and spaces are word boundaries; existing inner camel case is kept.
export function swiftName(segments) {
  const words = segments.flatMap((segment) => segment.split(/[-\s]+/)).filter(Boolean);
  return words
    .map((word, index) => {
      const head = index === 0 ? word[0].toLowerCase() : word[0].toUpperCase();
      return head + word.slice(1);
    })
    .join('');
}
