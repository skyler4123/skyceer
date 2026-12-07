// Streaming helpers for the product chatbot. They deliberately do not send
// cookies or a CSRF token: the Go streamer authenticates with the short-lived
// Bearer JWT issued by POST /companies/:id/chat/session.
//
// Docs: docs/AI_CHATBOT.md

export const fetchStream = async (url, { method = "POST", headers = {}, body, signal } = {}) => {
  const response = await fetch(url, {
    method,
    headers: {
      "Accept": "text/event-stream",
      "Content-Type": "application/json",
      ...headers
    },
    body: typeof body === "string" ? body : JSON.stringify(body),
    signal,
    credentials: "omit"
  })

  if (!response.ok) {
    const payload = await response.json().catch(() => ({}))
    const error = new Error(payload.errors?.join(", ") || `HTTP error! status: ${response.status}`)
    error.errors = payload.errors
    error.status = response.status
    throw error
  }
  if (!response.body) {
    throw new Error("Streaming is not available in this browser.")
  }

  return response.body.getReader()
}

export const consumeSse = async (reader, onEvent) => {
  const decoder = new TextDecoder()
  let buffer = ""

  const dispatch = async (raw) => {
    const data = raw
      .split("\n")
      .filter((line) => line.startsWith("data:"))
      .map((line) => line.slice(5).trimStart())
      .join("\n")
    if (!data) return

    let event
    try {
      event = JSON.parse(data)
    } catch {
      return
    }
    await onEvent(event)
  }

  while (true) {
    const { value, done } = await reader.read()
    if (done) break

    buffer += decoder.decode(value, { stream: true })
    let boundary = buffer.indexOf("\n\n")
    while (boundary >= 0) {
      const raw = buffer.slice(0, boundary)
      buffer = buffer.slice(boundary + 2)
      await dispatch(raw)
      boundary = buffer.indexOf("\n\n")
    }
  }

  buffer += decoder.decode()
  if (buffer.trim()) await dispatch(buffer)
}
