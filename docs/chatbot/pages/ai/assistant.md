---
id: ai-assistant
title: AI Assistant
kind: sidebar
group: AI Assistant
sidebar_item: Chat
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [system-faq, system-help-center, coming-soon-chat-help-desk]
last_verified: 2026-12-06
---

# AI Assistant

## What is this page for?

The AI Assistant is a chat box for asking an AI model a question and reading its answer. Answers
come from Gemini and are written in the language you use.

In this first version the assistant does **not** read your company's records, and it does not know
which page you are on. It is a general conversation, not a report or a search over your data.

## Where do I find it?

Open **AI Assistant** → **Chat** in the sidebar.

The page is web-only and open to every employee of the company.

## What do I see?

A header titled **AI Assistant** with a short description. At the start there is an empty state
titled **Start a conversation**, an explanation, and three example prompts.

Below the conversation is a message box and a **Send** button. While the assistant is working the
page shows **Thinking…** and the send button is disabled.

Every question and answer stays on the page until you leave it. **New chat** clears the
conversation and returns to the empty state.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Message box | **Ask anything…** | Where you type your question | No page change |
| Send | **Send** | Sends the typed question | Adds your question and the answer to the conversation |
| Example prompt | **Explain a business term in simple words** | Fills the message box with that question | No send until you press **Send** |
| Example prompt | **Draft a short message to a customer** | Fills the message box with that question | No send until you press **Send** |
| Example prompt | **Give me ideas to improve customer service** | Fills the message box with that question | No send until you press **Send** |
| New chat | **New chat** | Clears the conversation | Returns to the empty state |
| Retry | **Retry** | Sends the last question again after an error | Adds the answer to the conversation |

## Rules and consequences

- The conversation is not saved. Refreshing the page, closing it, or opening another page clears
  it.
- Pressing Enter sends the message; Shift+Enter adds a new line.
- A single message can be up to 4,000 characters. Longer text is rejected before it is sent.
- Only the latest part of the conversation is sent with a new question; very old turns are
  dropped.
- The assistant answers in the language you write in.
- There is no model picker. The company's administrator sets the model for the whole product.
- The answer is generated text and can be wrong. Check important details before using them.
- The assistant does not read your records, change anything, or run actions.

## If something goes wrong

**The assistant says it is not configured.**
The company has no Gemini API key set up. Ask an administrator to configure it. The rest of
Skyceer keeps working.

**It says it is busy right now.**
The AI service is rate-limited. Wait a moment and press **Retry**, or send the question again.

**It says the message could not be answered.**
The service refused that prompt. Rephrase it without the part that was refused.

**The answer is cut off or the request fails.**
Press **Retry**. If it keeps failing, wait and try a shorter question.

## Why can't I see it?

The page is available to every employee. If **AI Assistant** is missing from your sidebar, the
company's sidebar arrangement hides the group; open **Chat** from the sidebar search or ask an
administrator to restore the group.

## Mobile

AI Assistant is web-only. It is not part of the mobile app; open the product in a browser.

## Related pages

- [FAQ](../system/faq.md) — short answers about using Skyceer.
- [Help Center](../system/help-center.md) — open a support ticket when the product itself is wrong.
- [Chat & Help Desk](../coming-soon/chat-help-desk.md) — the reserved group for customer conversations.

## Not available yet

- Reading your company records while answering.
- Running actions, creating records, or changing settings from the conversation.
- Saved conversations or a history you can reopen.
- Choosing a different AI model.
- Using the assistant in the mobile app.
