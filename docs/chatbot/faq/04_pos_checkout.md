---
id: faq-pos-checkout
title: POS & checkout
kind: faq
source: In-app FAQ page
questions: 13
last_verified: '2026-12-05'
---

# POS & checkout

## What must be enabled before a cashier can use POS?

Three things must line up: the POS operation must be active at the branch, the cashier's role must be allowed by that operation, and at least one payment method must be active for the branch. The branch also needs products or services with selling prices, and a tax configuration if you charge tax. If the launch icon is disabled, the tooltip names the missing piece instead of failing silently.

**Where to go**

- Open **Operations** → **Operations**.
- Open **Platform** → **Payment Methods**.

## How do I start a sale, scan a barcode, and add a product or service?

Open POS from Operations, then use the search field at the top of the catalog: it doubles as the barcode input, and F1 focuses it. Type a name or code to search, or scan an exact product code to add one unit immediately. You can also click a product card or a service card, switch categories with the pills, and change the quantity in the cart. A code that is not found shows a message and leaves the cart unchanged.

## How do I serve several customers at the same time?

Use New Customer above the catalog to open another cart tab. Each tab keeps its own items, customer, and quantities, so you can pause one sale, serve the next person, and switch back. The tabs live in the browser, so a refresh keeps them but a different browser or tablet does not see them. You cannot close the last open tab, and closing a tab discards its cart after confirmation.

## How do I attach a customer, and when should I use walk-in?

Use the customer card in the sale panel and search by customer ID, phone number, or name; press Enter to attach the match. If the customer is not registered, leave the sale as Walk-in — it is a valid sale and keeps the receipt clean. Clear removes the attached customer and returns the tab to Walk-in. Attaching a customer is what lets the sale appear in that customer's order history and top-customer reports.

## Why is the quantity capped by the “in stock” number?

POS sells from one selling pile: the available quantity in the warehouse Skyceer chooses for selling, usually the main warehouse and oldest stock first. The cart cannot exceed that available number, and the server rejects an over-stock checkout even if the browser is out of date. The number is available (on hand minus reserved), not on hand, so an unpaid order or event hold can make a product look short. The warehouse name beside the number tells you which pile it is.

## Who sets the price, and can a cashier override it?

The server sets the price from the product or service record; the browser sends only item IDs and quantities, so a tampered cart cannot invent a cheaper price. A cashier cannot override the price at the till today, and there is no open-item or manual-price button. If a one-off price is needed, the current workaround is to create the item in the catalog with the intended price, or handle the difference outside POS. Manager-approved overrides with an audit trail are tracked in the backlog.

## How is tax applied at checkout?

POS reads each item's tax code, allocates any discount across the lines, and calculates tax per line. A code can add tax on top or include it in the price. The order line and invoice keep the code, rate, treatment, taxable amount, and tax amount, and the receipt groups tax by code. When a line has no code, the company default from Tax Config applies; a zero rate hides the tax row. A later rate change cannot rewrite an open sale or a paid receipt.

**Where to go**

- Open **Tax** → **Tax Config**.

## How do I apply a discount code?

Create the order first, then enter the code in the discount field and choose Apply; the field appears only after ORDER because the discount is reserved against a real order. A valid code shows its name and amount off, and the total updates before payment. Remove releases the code, as do void and an abandoned QR payment. The code is consumed only when the invoice is paid, and the receipt shows the discount line when it is greater than zero.

## How do cash payments, change, and QR payments work?

The payment buttons come from the payment methods appointed to the branch. For cash, enter the amount received or use a quick-cash button; POS computes the change live before you confirm. For QR, POS shows the code and waits for the gateway confirmation; Cancel while waiting voids the pending transaction and releases the order. A paid sale shows Print Receipt and New Sale, and the payment is recorded against the invoice, not against the cart.

## How do I void a sale before payment, and what is released?

After ORDER, use Cancel on the sale panel and confirm the void. Skyceer cancels the order in the database, releases its stock reservation, and releases any discount code reserved on it. The tab returns to an editable state or a new sale, depending on where you were. This is a pre-payment void only; a paid sale must go through the refund process, where money and stock reversal are handled separately.

## How do I print a receipt, and what does it contain?

After payment, choose Print Receipt; Skyceer opens the browser print dialog with an 80 mm slip layout containing the branch, time, cashier, lines, subtotal, discount, tax, total, tender, and change. Only the slip is printed, not the whole application. This uses the browser and the operating system's printer, so a thermal receipt printer needs its own driver. There is no direct thermal-printer integration yet.

## How do I lock and unlock the terminal?

Use Lock Terminal in the POS header. The lock is enforced by the server, not just by the screen, so checkout and payment return a locked response until someone unlocks it with a valid password. The cart stays behind the overlay, so a short break does not lose the sale. Unlocking requires the signed-in user's password and is recorded as a terminal action.

## What can’t I do in POS today?

POS is a checkout surface, not a full till manager. It does not refund or exchange a paid sale, open a cash drawer, count a float, close a cash shift, override a price, sell an open item, split one payment across methods, work offline, or drive a thermal printer directly. Paid refunds belong to the Refunds workflow, and cash/shift closing belongs to Store Manager. These are deliberate current limits, not hidden buttons, and each is tracked in the backlog.
