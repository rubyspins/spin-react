import { formatBadge } from "./jsHelper.js"

/**
 * Plain JSX React component importing a plain JS helper.
 * @param {{ label: string, count: number }} props
 */
export function JsxBadge(props) {
  return <span data-testid="jsx-badge">{formatBadge(props.label, props.count)}</span>
}
