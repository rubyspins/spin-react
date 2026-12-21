/**
 * Plain JS helper used by JSX and Civet modules.
 * @param {string} label
 * @param {number} count
 * @returns {string}
 */
export function formatBadge(label, count) {
  return `${label}: ${count}`
}
