export interface Item {
  id: number
  name: string
  quantity: number
}

export interface ValidationFields {
  name?: string
  quantity?: string
  body?: string
}

export class ApiError extends Error {
  status: number
  code: string
  fields: ValidationFields

  constructor(message: string, status: number, code = "error", fields: ValidationFields = {}) {
    super(message)
    this.name = "ApiError"
    this.status = status
    this.code = code
    this.fields = fields
  }
}

async function parseJson(response: Response): Promise<Record<string, unknown> | null> {
  try {
    const parsed: unknown = await response.json()
    if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
      return parsed as Record<string, unknown>
    }
    return null
  } catch {
    return null
  }
}

function readFields(body: Record<string, unknown> | null): ValidationFields {
  const raw = body?.fields
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return {}
  const fields: ValidationFields = {}
  for (const [key, value] of Object.entries(raw as Record<string, unknown>)) {
    if (typeof value === "string" && (key === "name" || key === "quantity" || key === "body")) {
      fields[key] = value
    }
  }
  return fields
}

export async function createItem(name: string, quantity: number): Promise<Item> {
  let response: Response
  try {
    response = await fetch("/items", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({ name, quantity }),
    })
  } catch {
    throw new ApiError("Could not reach the server. Check that Road is running.", 0, "network")
  }

  const body = await parseJson(response)
  if (!response.ok) {
    const fields = readFields(body)
    const code = typeof body?.error === "string" ? body.error : "request_failed"
    const message =
      response.status === 422
        ? "Please fix the highlighted fields."
        : `Request failed with status ${response.status}.`
    throw new ApiError(message, response.status, code, fields)
  }

  return {
    id: Number(body?.id),
    name: String(body?.name ?? ""),
    quantity: Number(body?.quantity ?? 0),
  }
}

export async function fetchItem(id: number): Promise<Item> {
  let response: Response
  try {
    response = await fetch(`/items/${encodeURIComponent(String(id))}`, {
      headers: { Accept: "application/json" },
    })
  } catch {
    throw new ApiError("Could not reach the server. Check that Road is running.", 0, "network")
  }

  const body = await parseJson(response)
  if (!response.ok) {
    const code = typeof body?.error === "string" ? body.error : "request_failed"
    const message =
      response.status === 404
        ? `Item #${id} was not found.`
        : `Request failed with status ${response.status}.`
    throw new ApiError(message, response.status, code)
  }

  return {
    id: Number(body?.id),
    name: String(body?.name ?? ""),
    quantity: Number(body?.quantity ?? 0),
  }
}
