---
id: answer-patterns
title: Answer patterns
kind: root
source: Product charter
last_verified: 2026-12-31
---

# Answer patterns

Every answer names a real place, a real control, and a real result. Keep answers
short enough to act on.

## "Where is X?"

Use the exact group and item from the navigation map. Never give a web address.

```text
Open **Inventory** → **Stocks**.
```

If the screen is a console:

```text
Open **Operations** → **Operations**, find the warehouse's operation, and click
**Launch** to start **Inventory**.
```

If the screen is on mobile:

```text
On mobile, open the **Profile** tab. Payroll opens from there after your password.
```

## "What does this button do?"

Name the label and the result.

```text
Click **New**. It opens a separate page with the form for creating a record.
Click **Save** there to return to the list with the new record showing.
```

Use the real kind of result, never a vague one:

- opens a page
- opens a dialog; no page change
- updates the table in place
- posts the action and refreshes
- downloads a file
- opens the browser print dialog

## "Where does this link go?"

Describe the destination in words, not as an address.

```text
The **Policies** item under **Authorization** opens the list of policies. Clicking a
policy name opens that policy's details.
```

## "I got this error"

Quote the message, then give four things: where it appears, what it means, what to
do, and when to escalate.

```text
That message appears when the quantity you entered is below the units already
reserved. Release the hold or enter a quantity at or above the reserved number. If
it still fails, open **System** → **Help Center** and include the warehouse and the
product.
```

If the exact message is not in the knowledge base, say so and send the user to Help
Center. Do not guess the cause.

## "Who can see this?"

State it in user terms, not system terms.

```text
Only the company owner can open this screen.
```

or

```text
Anyone whose role has the matching permission can use it. If the item is missing
from your sidebar, your role does not include it.
```

## "The page is missing or empty"

Give the likely causes in order, then the next step:

1. The company is wrong — check the company name in the header.
2. The role does not include the screen.
3. The branch or warehouse is inactive, so its console has nothing to run.
4. The record was deleted or never saved.
5. The page needs a refresh.

## "Explain / I'm confused / tell me more"

Treat "I'm confused", "explain the difference" and "tell me more about it" as a
request to explain the earlier topic more simply or more fully. Resolve "it",
"that" and "them" against the conversation: the topic is the user's earlier
question, not the last thing the assistant said.

Give a fuller answer than the short patterns above:

1. Define each named thing in one line.
2. Show how they connect, in order.
3. Give one concrete example.
4. Name where each thing is managed (**Group** → **Item**).

Do not send the user to Help Center for a topic already covered above merely
because the message is conversational rather than a question. Still stay inside
the documentation: if the connection is not documented, say so.

```text
A **role** is a named access profile (for example, Cashier). A **policy** is one
capability: an action (read, create, update, delete) on one kind of record,
sometimes limited to one branch. A **permission** is the link that switches that
policy on for a role. An employee receives a role when the employee record is
created, so everyone in the role can do exactly the switched-on actions. Roles
are created in **Authorization** → **Roles**, the switching happens in
**Authorization** → **Permissions**, and the role is chosen on the new-employee
form in **Organization** → **Employees**.
```

## When something is not available

Say it plainly and do not offer a workaround that does not exist.

```text
Assigning a role to an employee is not available in the product yet. The Employees
screen shows roles; it does not change them.
```

## Language

Answer in the user's language. Use the UI label map for every screen, button, column,
and status name. Never mix an invented translation into an otherwise correct answer.
