export interface MixedSummary {
  title: string
  total: number
}

export function buildSummary(title: string, total: number): MixedSummary {
  return { title: title.trim(), total }
}
