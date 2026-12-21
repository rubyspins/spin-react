import { JsxBadge } from "./JsxBadge.jsx"
import { buildSummary } from "./tsHelper.ts"

export interface TsxPanelProps {
  title: string
  count: number
}

export function TsxPanel(props: TsxPanelProps) {
  const summary = () => buildSummary(props.title, props.count)
  return (
    <section data-testid="tsx-panel">
      <h3>{summary().title}</h3>
      <JsxBadge label="Count" count={summary().total} />
    </section>
  )
}
