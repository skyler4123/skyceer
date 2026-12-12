import { marked } from "marked"
import DOMPurify from "dompurify"

// Shared Markdown → sanitized HTML conversion for long-form bodies
// (Documents, legal pages). This is the single place that wires the
// vendored marked + DOMPurify pair together.
export const renderMarkdown = (source = "") => DOMPurify.sanitize(marked.parse(String(source ?? "")))
