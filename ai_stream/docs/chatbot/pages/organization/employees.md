---
id: organization-employees
title: Employees
kind: sidebar
group: Organization
sidebar_item: Employees
mobile: web-only
audience: [employee]
permissions: permission-based
depth: quick
related: [organization-branches, organization-departments, organization-employee-groups, authorization-roles, concept-access-control, task-set-up-and-use-a-role]
last_verified: 2026-12-17
---

# Employees

## What is this page for?

An employee is a person record inside the company: their name, employment type,
branch, category, departments, and the role they belong to. Employees also carry
attendance, shifts, and payroll; this page is where the person record is created and
kept up to date.

An employee is not the same as a login. A person can exist here without ever signing
in. Only the company owner can give an employee a login; the invite email lets the
person set their own password, and the login is shown read-only on the detail page.

## Where do I find it?

Open **Organization** → **Employees** in the sidebar.

The page is web-only for editing. The same employee record backs the **Profile** tab in
the mobile app, where the person can see their own details.

It is available to anyone whose role includes reading employees; creating and editing
need the matching create and update permissions.

## What do I see?

A filter bar with a **Category** select, a **Branch** select starting at “All
Branches”, and a **Search** button.

Below it, a table. The columns come from the Dynamic Tables configuration for this
page; by default they are **Employee Name**, **Code**, **Type**, and **Status**, and
**Category** is inserted after the name.

- The employee name links to the detail page. An unnamed employee shows “Unnamed
  Employee”.
- The edit pencil sits at the end of each row.
- Page controls at the bottom move between pages.

The detail page shows the photo, code, employment type, **Work Email**, **Status**,
**Branch**, **Category**, **Departments**, and **Roles**. When the employee has a
linked login, a **User Account** section adds **Account Email** and **System Role**
(the login account itself carries no name, phone, or username — those live on the
employee record). Category-specific fields appear
under **Properties**. Category fields labelled sensitive start hidden in tables and show
masked in lists and details unless you are the company owner or the employee the record
belongs to. Fields with no sensitive label are treated as not personal data and behave
normally.

The new-employee form asks for a **Category**, **Full Name**, **Work Email**,
**Employment Type**, **Branch**, **Description**, and category-specific **Properties**.
The company owner also sees an optional **Role** select and a **Create a login for this
employee** checkbox. Everyone else sees a note that only the owner can create logins or
assign roles.

The edit page shows the same profile fields plus a **Login access** card for the owner.
With no login, the card says the employee cannot sign in and offers **Create login**.
With a login, it shows the **Account Email** and offers **Resend invitation email**.

## Buttons and destinations

| Control | Exact label | What it does | Destination |
|---|---|---|---|
| Add employee | **Add** | Opens the form for a new employee | Opens a separate form page |
| Row name | the employee name | Opens the employee detail page | Opens the employee detail page |
| Edit | pencil icon or **Edit Employee** | Opens the edit form | Opens a separate edit page |
| Save new employee | **Save Employee** | Creates the employee | Returns to the detail page with a success message |
| Save changes | **Save Changes** | Saves the edited fields | Returns to the detail page with a success message |
| Create login | **Create login** | Opens a form for the employee's login email | Confirms the address before sending the invitation |
| Send invitation | **Send invitation** | Creates the login and emails a password setup link | Returns to the edit page with a success message |
| Resend invitation | **Resend invitation email** | Sends a fresh password setup link to the linked account | Stays on the edit page with a success message |
| Cancel | **Cancel** | Leaves without saving | Returns to the previous page |
| Back | **Back to Employees** | Returns to the list | Opens the Employees list |
| Change photo | tap or click the photo | Uploads a new profile photo | Saves in place; JPG or PNG up to 500KB |

## Rules and consequences

- The Export button tooltip warns that sensitive values are masked for most people and hidden columns are skipped in the file.

- The employee form shows a reminder under Properties when the category has fields: sensitive fields stay hidden and masked, and when none are labelled sensitive the reminder says fields are treated as not personal data by default.

- The list page shows a "Sensitive fields are protected" notice when the selected category has sensitive fields; when none are labelled sensitive it shows a reminder that fields are treated as not personal data by default.


- A full name is required.
- The employment type is required: Full Time, Part Time, Contractor, or Intern. The
  owner type is not offered here.
- The **Status** select uses the shared workflow status list (Draft, Pending,
  Confirmed, In progress, Completed, and the other values in that list). Changing it
  keeps the employee record and does not touch their login.
- The category decides which extra fields appear under **Properties**.
- Category fields labelled sensitive are treated as sensitive personal data: hidden from
  tables by default, masked in lists and details except for the company owner and the
  employee the record belongs to, and kept out of search and filters. Fields labelled
  not personal data or basic — including unlabelled fields — show and search normally;
  use the name, code, and configured standard columns to find a record when its value
  sits in a sensitive field.
- To work with sensitive fields safely: label them in **Platform** → **Dynamic
  Properties** before entering data, give edit access only to people who should see real
  values in forms, and do not rely on searching or exporting sensitive values — exports
  skip hidden columns and mask sensitive values for everyone except the company owner,
  platform staff, and the employee the record belongs to.
- **Role** is optional at creation. It decides which pages the employee can use. Once
  the employee exists, roles are shown read-only on the detail page.
- Only the **company owner** sees the **Role** select and the login controls. Everyone
  else can still create and edit the employee record.
- A login is optional. An employee with no login cannot sign in.
- The login email is separate from the employee's **Work Email**; changing either one
  later does not change the other. The login email belongs to the User account.
- The invited person receives a password setup link that expires in **15 minutes**.
  Nobody, including the owner, ever sees the generated password.
- **Resend invitation email** sends a fresh 15-minute link. A completed password setup
  invalidates the older links.
- A login is tied to **one owner**. The same login can be used for that owner's other
  companies, but it cannot be shared with a different owner.
- If the email already belongs to an account created by the same owner, the employee is
  linked to that account instead of creating a second one. An account owned by another
  owner, or an unowned self-signup account, is refused.
- Departments are shown on the detail page and are read-only.
- Employees cannot be deleted from this page.

## If something goes wrong

**The form will not submit and the name field is highlighted.**
A full name is required. Enter one and save again.

**“Failed to load employees.”**
The list did not load. Reload the page. If it keeps failing, open **System** → **Help
Center**.

**“Failed to load employee.”** or **“Employee not found.”**
The employee may have been removed, or the page did not load. Go back to
**Organization** → **Employees** and open the record again.

**The new photo is rejected.**
Use a JPG or PNG file up to 500KB. Larger or other formats are refused.

**An employee cannot sign in.**
The employee has no linked login, or the linked account has not set a password yet.
The company owner can open the employee's edit page and use **Create login** or
**Resend invitation email**.

**“Email is required to create a login.”**
Enter the address that should receive the password setup link.

**“This email already has an account that is not managed by this owner. Use a different email.”**
That address already has a self-signup account with no owner. It cannot be claimed
from this page; use the person's other email address.

**“This email already belongs to another owner's account. Use a different email.”**
That address is already a login under a different owner. A login belongs to one owner
and cannot be shared across owners; use the person's other email address.

**“This email belongs to an account that cannot be used as an employee login.”**
The account is a company owner or customer account, not an employee login. Use a
different email address for the employee login.

**“This user is already linked to another employee in this company.”**
The same account is already the login for another employee here. Use a different
email or edit the existing employee instead.

**“That password reset link is invalid.”**
The 15-minute link expired or was already used. Ask the company owner to send a new
invitation from the employee's edit page.

**“Only the company owner can create logins or assign roles.”**
The employee record can still be created or edited, but login and role controls are
owner-only.

## Why can't I see it?

The page needs permission to read employees. If the item is missing from your sidebar,
your role does not include it. Ask the company owner to check your role on the
Permissions page. **Add** and the edit pencil need separate create and update
permissions. The **Role** select and **Login access** card are owner-only on top of
those permissions.

## Mobile

The **Profile** tab in the mobile app shows the signed-in employee's own record, with
the same identity and branch details. Editing is web-only. Payroll is opened from
Profile behind a password step.

## Related pages

- [Branches](branches.md) — where the employee works.
- [Departments](departments.md) — the units the employee belongs to.
- [Employee Groups](employee-groups.md) — the teams the employee is part of.
- [Roles](../authorization/roles.md) — the access profile shown on the record.
- [How roles and permissions work](../../concepts/access-control.md) — how roles, policies, and permissions fit together.
- [Set up and use a role](../../tasks/set-up-and-use-a-role.md) — the step-by-step recipe, including choosing the role at creation.

## Not available yet

- Changing an employee's roles after creation. The role is chosen when the employee is
  created and then shown read-only.
- Assigning a department to an employee. Departments are shown read-only.
- Removing a login or changing the login email after it is created.
- Deleting an employee.
- Editing an employee from the mobile app.
