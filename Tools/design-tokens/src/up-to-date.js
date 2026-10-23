// Compares committed and freshly generated file contents, ignoring CRLF/LF
// differences introduced by git checkouts on Windows.
const normalize = (text) => text.replace(/\r\n/g, '\n');

export function isUpToDate(committed, generated) {
  return normalize(committed) === normalize(generated);
}
