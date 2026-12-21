// Plain JavaScript helpers imported directly by TypeScript and Civet modules.

/**
 * Formats an integer quantity with singular/plural unit wording.
 * @param {number} count
 * @returns {string}
 */
export function formatQuantity(count) {
  return count === 1 ? "1 unit" : `${count} units`
}

/**
 * Normalizes an item name entered in the form.
 * @param {string} raw
 * @returns {string}
 */
export function normalizeItemName(raw) {
  return raw.trim()
}
