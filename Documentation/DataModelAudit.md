# Alfas — Database Audit and Proposed New Design

**Date:** 2026-08-04
**What I looked at:** the whole project — `app/`, `routes/`, `database/migrations/`, `resources/js/`, `Documentation/`, and the real data in `backup-20260626.sql`.

## Files that go with this document

| File | What it is |
|---|---|
| `Documentation/schema.dbml` | The database **as it is today**. Paste it into <https://dbdiagram.io/d> to see the picture. |
| `Documentation/schema.sql` | The same thing as plain SQL, tables only, no data. |
| `Documentation/TargetDataModel.dbml` | The **new design I propose**. Also for dbdiagram.io. |

## A few words I could not avoid

| Word | What it means here |
|---|---|
| **NULL** | Empty. The column has no value at all. |
| **Column** | One field in a table (for example `price`). |
| **Foreign key** | A column that points to a row in another table. |
| **UNIQUE** | A rule: the database refuses to save a second row with the same value. |
| **CHECK** | A rule the database tests before it saves a row. If the test fails, it refuses. |
| **Enum** | A column that only accepts words from a fixed list. |
| **Migration** | A file that changes the shape of the database. |
| **Pivot table** | A small table that joins two other tables together. |

---

## 0. How I did this

I checked everything three times, in three different ways, so that no conclusion rests on a name alone.

1. **I read the code.** All 21 models, all 6 services (including the half-finished rewrite in `app/Services/Revenue/`), all 33 controllers, `routes/api.php`, all 5 console commands, and all 79 migrations in the order they run.

2. **I measured the real data.** For every column in every table I counted how many rows are empty and how many different values it holds. This is important: it tells the difference between "this column is empty sometimes, by design" and "nobody has ever filled this column". It also shows when a column that looks like a choice of many values only ever holds one. Every number in this document comes from `backup-20260626.sql` (24 invoices, 62 revenue shares, 11 plans, 48 offers, 32 users, 18 businesses).

3. **I read the frontend.** The Pinia stores, `services/api.js`, `enums/`, and the dashboards — to find facts the screen has to rebuild by itself because the database does not hold them.

**Two honest warnings about the numbers.**

**They are only a hint, never proof of current behaviour.** The dump was taken on 2026-06-26. Code written after that date cannot show up in it. This caught me once already: I reported that `invoices.status` is never filled, but a fix three days after the dump started filling it for plan purchases (see the correction in F3). Where a number below matters, read the code as well — the code is the only statement of what happens today.

**Small numbers.** There are only tens of rows. "Empty on all 24 invoices" is good evidence that the running code never filled it, and in every case I checked the code too. It is *not* proof that nobody ever planned to use it.

**And every database here is a development instance.** Local, staging and production are all rebuilt with `migrate:fresh --seed` or re-imported from staging, and no real money has moved. So nothing in this document proposes preserving existing rows, and no fix below needs a backfill.

---

## 1. What this app really does

I write this down first because several problems below exist only because nobody ever wrote it down.

Alfas sells **savings plans that last a fixed number of days**.

- The catalogue is split into **verticals** (`alfa_modules`: Turismo, Cosmética, Hogar, Nutrición, Alfas huésped). Each vertical has its own prices, its own minimum discount, and its own area size.
- A **shop** joins through an **agreement** that an **agency** arranges. The shop then publishes **offers**: a normal price plus a discount percentage. These are templates. There is no stock. Many people can use the same offer.
- A **client** buys a **plan** for one vertical and one place. While the plan lasts, the client may use each offer once, and pays the discounted price straight to the shop through MercadoPago.
- Plans reach clients in four ways: the client buys it, an agency sells it, a **host** (a hotel) buys it for a guest, or an admin gives it away free because an outside person recommended the client.
- When a plan ends, the offers the client never used are put on a **public marketplace** automatically, with a **smaller** discount. Anyone can buy them. The shop still gets exactly the money it expected. Alfas keeps the difference as **commission**.
- That commission is split between Alfas, the agency of that area, the shop of that area, and the host, following **split rules**. The money piles up for each of them, and later they ask to withdraw it.

So the business has eleven real things in it: person, login, partner company, vertical, area, agreement, offer, plan, **voucher**, order + payment, and money share + withdrawal.

The database today models seven of them. The other four are faked.

---

## 2. What I found

I sorted these by how much damage they can do, not by size.

---

### F1 — If a payment message arrives twice, the customer is charged twice

**Proof.** The table `mercado_pago_invoices` has no UNIQUE rule on `payment_id`. Its only rule is on `id`. So the same MercadoPago payment can be saved twice, and nothing stops it.

`PaymentProcessingService::processMercadoPagoPayment()` (`app/Services/PaymentProcessingService.php:45-62`) does seven writes one after another — invoice, payment record, mark as sold, purchase, split the money, send emails. Not one of them asks first: "did I already handle this payment?". The plan path has the same hole (`app/Services/PlanService.php:356`).

**Why it hurts.** MercadoPago sends the message again if it is not sure you got it. A user pressing F5 on the return page also sends it again. The result: a second invoice, a second purchase, and **the money split a second time**. Real people would be credited twice.

It has not happened yet — the 24 payment records all have different ids. Nothing prevents it.

**Fix.** Put a UNIQUE rule on the pair (payment provider, payment id). Save the payment row **first**. Then a repeated message fails on that rule, and the whole thing stops before any money moves.

---

### F2 — Money is stored in a way that can lose cents, and nothing checks that the split adds up

**Proof.** Money is `numeric(10,2)` and percentages are `numeric(5,2)`. The share for each person is worked out in PHP like this (`RevenueDistributionService.php:146`):

```php
$amountPerStakeholder = ($baseAmount * $percentagePerStakeholder) / 100;
```

and `$percentagePerStakeholder` is `$rule->percentage / $stakeholderCount` — a division with no rounding. Three people at 33 / 34 / 33 of an odd amount cannot come out exact. No rule in the database says the parts must add up to the whole.

**Why it hurts.** Cents drift away in the exact table whose job is telling people how much they are owed. Today the totals do match, but only because there is little data and the percentages happen to be easy numbers.

**Fix.** Store money as whole cents (`bigint`). Store percentages as hundredths of a percent (10000 = 100%), so a set of shares can add up to exactly 10000 with no rounding. Add a CHECK rule on the order: total = shop's part + commission. Then the split can never fail to add up. Put the leftover-cent handling in one shared function.

---

### F3 — The `invoices` table has 48 columns. 27 are empty on every row. It has two "status" columns, and the one named `status` is the wrong one

**What I measured on all 24 invoices.**

Empty on every row: `total_paid`, `business_discount_rate`, `platform_markup_rate`, `marketplace_discount_rate`, `marketplace_discount_amount`, `business_net_amount`, `platform_fee_amount`, `issue_date`, `due_date`, `cancelled_at`, `refunded_at`, `refund_reason`, `external_reference`, `description`, `service_period_start`, `service_period_end`, `business_id`, `subtotal`, `tax_rate`, `tax_amount`, `billing_city_id`, `service_city_id`, `invoice_number`, `fiscal_document_type`, `sent_at`, `viewed_at`, `last_reminder_at`.

Always the same value: `currency = 'ARS'`, `tax_compliant = false`, `reminder_count = 0`, `payment_reminder_enabled = true`.

Also `status = 'pending'` on all 24 rows, including the 13 that are paid — **but that measurement is stale, see the correction below.**

Actually useful: `payment_status` (13 `completed`, 11 `pending`).

**Why it hurts.** One real bug, and one thing that only looks like a bug.

**The real bug — `total_paid`. PARTLY FIXED on 2026-08-04, see §6.**

**16 of the 41 split rules** name the column `total_paid` as the amount to use. That column was empty on **every** invoice. `RevenueDistributionRule::getAmountFromInvoice()` (`app/Models/RevenueDistributionRule.php:88`) hid this by resolving it as `$invoice->total_paid ?? $invoice->total_price`. So 39 % of the split rules quietly used a different column than the one they name.

The two columns are genuinely different things:

- `total_price` is **our** number. The code calculates it, puts it inside the payment request's `external_reference`, MercadoPago carries that text untouched, and the callback reads it back out. It is what we *asked for* — never proof of a charge.
- `total_paid` is what MercadoPago says it **actually charged** (`$payment->transaction_amount`). Until 2026-08-04 that value was only ever written to a log line.

So the rules were right and the code was wrong. `total_paid` is now written at all four points where a payment completes. What is still open is listed in §6.

**The two status columns — my first reading of this was wrong. Corrected 2026-08-04.**

I reported that `status` is never filled. It is, for most invoices. The truth:

- `invoices.status` starts at `'pending'` (a database default).
- **Plan** purchases set it to `'paid'` after payment — `PlanService` lines 464, 568 and 743. That was added on **2026-06-29** in commit `162c61c`.
- **Product** purchases never set it. `PaymentProcessingService` writes `payment_status` but not `status`, so a paid product invoice stays `'pending'` for ever.

My measurement showing `'pending'` on all 24 rows came from a dump taken **2026-06-26** — three days before that fix existed. So the numbers described a database older than the code.

**So what should happen to `status`? Delete it.** Not "start filling it properly".

Checked on 2026-08-04: nothing reads that column. No query filters on it, `InvoiceResource` does not send it, the frontend never receives it. The only code that mentions it is the ten dead methods on the `Invoice` model (see F15). `payment_status` already carries the real state.

Keeping it would mean adding a line to `PaymentProcessingService` to maintain a column nobody reads, in a table the redesign replaces. Deleting it means removing the column and the three `'status' => 'paid'` writes in `PlanService`. Deletion is less work and leaves less to be wrong.

**Fix.** A new `orders` table with six money columns that all mean something: normal price, discount, markup, total paid, shop's part, commission. One status column. Split rules point at a column that is guaranteed to have a value. Invoice numbers, tax fields and payment reminders come back later, when there is a feature that actually fills them.

---

### F4 — `invoice_type` is one word that tries to say three separate things, and adding a new one needs a migration

**Proof.** Eight allowed words: `direct_plan_purchase`, `agency_plan_sale`, `host_plan_sale`, `local_product_purchase`, `marketplace_product_purchase`, `platform_marketplace_sale`, `host_marketplace_product_purchase`, `admin_invitation_marketplace_product_purchase`.

Three migrations exist only to allow one more word: `2026_03_02_..._fix_invoice_type_constraint`, `2026_03_04_..._add_host_marketplace_invoice_type`, `2026_05_13_..._add_admin_invitation_marketplace_invoice_type`.

The word is chosen by four nested `if` checks that look at the old plan and at the old plan's own invoice (`PaymentProcessingService.php:161-170`). Later, `RevenueDistributionService` checks whether the word is in a hand-written list, in four different places (`:277`, `:449`, `:23`, `:36`).

**Why it hurts.** Those eight words are really three separate questions mixed into one:

- What was sold? (a plan, or a voucher)
- How did the buyer get it? (directly, through an agency, through a host, as a gift, on the marketplace)
- For marketplace sales: how was the *original* plan sold?

Because it is one word, every new sales channel means changing the database, then hunting for every hand-written list that needs the new word.

**Fix.** Two columns instead of one: `kind` (2 values) and `channel` (5 values). Plus `source_plan_id` on the order, so the original plan is one step away instead of four nested `if`s. Split rules then match on these columns.

---

### F5 — The voucher does not exist as a table. It is faked with two tables and the same query written three times

This is the biggest design problem. Everything about the marketplace is awkward because of it.

**Proof.** A plan creates no rows at all. The documentation admits it (`Documentation/ProductsAndVouchers.md:68`): *"No explicit allocation records are created"*. So "which offers can this client use?" is worked out again from scratch, and the same logic is written out three times:

- `BusinessController::businessesForClient()` — `app/Http/Controllers/BusinessController.php:93-121`
- `ProductController::productsForClientBusiness()` — `app/Http/Controllers/ProductController.php:198-218`
- `ExpirePlans::autoListUnusedProductAllocations()` — `app/Console/Commands/ExpirePlans.php:79-124`

`ExpirePlans` even has a comment admitting the danger: *"The eligible set MUST match what BusinessController::businessesForClient showed during the plan, so the geographic filter is resolved identically here."* Three copies of one rule, kept the same by hand.

Then the two states a voucher can be in live in two different tables:

- **used** → `purchases`. `quantity` is 1 on all 12 rows.
- **for sale on the marketplace** → `market_products`. `seller_type` is `'platform'` on all 26 rows (the other allowed value, `'client'`, is dead since manual selling was removed). `user_id` is `14` on all 26 rows — always the plan owner, and no code branches on it.

And the two rules the business depends on are only enforced by queries, not by the database:

- "one person can use one offer only once" — done with `whereDoesntHave('purchases', ...)`. There is no UNIQUE rule on `purchases`.
- "one listing per offer per finished plan" — nothing at all. `market_products` has 26 rows for only 13 different offers.

**Why it hurts.** The three copies **will** drift apart. When they do, a client either gets their unused vouchers sold too early, or loses vouchers they were entitled to. Two people can buy the same listing at the same time and nothing stops them. And after the fact you cannot answer "what was this plan actually worth to this client", because the entitlement was never written down.

**Fix.** One table, `plan_vouchers`: the right to use one offer under one plan. One clear life story: `granted → redeemed → used`, or `granted → listed → sold`, or `expired`. Two UNIQUE rules turn the two business rules above into database rules. This table replaces both `purchases` and `market_products`.

**When to create the rows:** I recommend creating a voucher row on the first action (use it or list it), not at the moment the plan starts. That way offers published while the plan is running are still available. Then define "which offers can this client use" **once**, as a database view, so the three places above all use the same single definition.

---

### F6 — A host is stored as a fake shop

**Proof.** `AgreementController::acceptInvitation()` (`app/Http/Controllers/AgreementController.php:210-240`) creates a `Business`, then a `Person` pointing at it, then a `User` with `role = 'host_user'`.

`agreements.business_id` is allowed to be empty **only** so the row can exist before the host accepts (migration `2025_08_17_202147_make_business_id_nullable_in_agreements_table`). It is empty on 44% of agreements.

So "find the hosts in this area" needs a three-table join, filtered by a role word:

```php
DB::table('people')
  ->join('businesses', 'people.business_id', '=', 'businesses.id')
  ->join('users', 'users.person_id', '=', 'people.id')
  ->where('users.role', 'host_user')          // <- the only thing that says "this is a host"
```

The same code appears at `RevenueDistributionService.php:605-610`, again at `:774-777`, and again in `app/Services/Revenue/GeographicLookup.php`.

**Why it hurts.** A host has no offers, no MercadoPago shop account, and no minimum discount. But it gets all those columns anyway. Any query over `businesses` that forgets the role filter quietly mixes hosts in with real shops — including the marketplace and the client's shop list. And the answer to "what kind of thing is this?" lives in a **different table** from the thing itself.

**Fix.** One `organizations` table with a `kind` column: `platform`, `agency`, `merchant` (shop), or `host`. Agreements point at a partner that can never be empty. An agreement that nobody has accepted yet is an invitation, not a half-built agreement.

---

### F7 — "Who owns this shop" is a guess. "Who is Alfas" is hardcoded in four different ways

**Guessing the owner.** `agencies` has an `owner_id` column. `businesses` has nothing like it. So the shop owner is simply whoever comes back first:

```php
$sellerPerson = $product->business->people()->first();   // PaymentProcessingService.php:173
```

and in the screen layer: `$this->business->people->first()?->user?->email` (`app/Http/Resources/AgreementResource.php:17`).

That person's id is then written into `invoices.seller_person_id`, and that person receives **100% of the money** from every local sale (`RevenueDistributionService.php:331`). If a shop has two employees, the money goes to whichever row the database happens to return first.

**Four ways to say "Alfas".**

| Where | How Alfas is identified |
|---|---|
| `PlanService.php:432` | `'seller_person_id' => 1` — the number 1, written by hand |
| `PlanService.php:534`, `AgencyController.php:97` | `config('app.platform_person_id', 1)` |
| `RevenueDistributionService.php:231-243` | a helper: config, or else the first admin, or else `1` |
| `RevenueDistributionService.php:425` | `return [1];` — inside the same class that has the helper above |

**Why it hurts.** Money is sent to a magic row number. If person 1 is ever edited, merged or deleted, the money quietly goes somewhere else. And because there are four definitions, they can disagree, so Alfas's own accounts will not match.

**Fix.** Add a table that says which person belongs to which company, with a flag marking the owner. Then ownership is a stored fact, not a guess. Alfas becomes a normal row in `organizations` with `kind = 'platform'`, pointed at by a foreign key like everyone else. No hand-written numbers.

---

### F8 — The area of a city is stored in four different places, and they can disagree

**Proof.** The same question — "is this city divided into zones, and which zone am I in?" — is answered by four separate mechanisms:

1. `cities.alfa_zone`, a true/false column. Read at `BusinessController.php:97`, `ProductController.php:202`, `ExpirePlans.php:85`.
2. The `alfa_zones` table. It has **22 992 rows for 22 963 cities**, one city per row. It is almost an exact copy of the `cities` table — only about 29 cities have more than one zone. Added by migration `2026_05_25_000001`.
3. A hand-written list of five city ids **in the backend**: `$capitalCityIds = [2755, 21415, 12452, 16549, 16501]` (`BusinessController.php:210-215`).
4. **The same five ids again in the frontend**: `resources/js/enums/neighborhoodCities.js`. Its own comment says: *"Keep this in sync with the backend list in BusinessController::getBusinessLocations()."*

And the choice between city-size and zone-size is not read from any of those four. It is read from the **money split rules table**:

```php
$geographicScope = RevenueDistributionRule::where('alfa_module_id', $plan->alfa_module_id)
    ->where('location_context', 'plan_location')
    ->where('receiver_role', 'business')
    ->value('geographic_scope') ?? 'zone';
```

This exact block appears at `BusinessController.php:93`, `ProductController.php:198` and `ExpirePlans.php:79`. Only 3 of the 41 rules fill `geographic_scope` at all, so the quiet fallback `?? 'zone'` is what actually decides, for nearly every vertical.

There is also a fifth level that does not exist: **country**. The `states` table has **no** `country_id` column, but `RevenueDistributionService.php:392` and `:411` read `$city->state->country_id ?? null` (always empty), `'country'` is one of the cases in four `switch` blocks, and the frontend carries a hand-written list of 193 countries (`resources/js/stores/country.js`).

**Why it hurts.** Which shops a client can see is decided by four sources that can disagree. One of them is a table about money splits. Two of them are lists kept in step by hand, in two different languages. This is the most likely place for a client to be shown the wrong shops.

**Fix.**

- One clear chain: country → state → city → zone → neighborhood. Every link required, never empty.
- **Every** city gets at least one zone (a default zone covering the whole city). Then finding a zone never needs a fallback, and "is this city divided?" simply becomes "does it have more than one zone?". This deletes `cities.alfa_zone` and both hand-written lists.
- Move the city-or-zone choice onto `alfa_modules`, where it belongs. It describes the vertical, and then the catalogue code and the money code read the same single column.
- Add a `countries` table, so the code that already assumes it exists stops quietly getting nothing.

---

### F9 — A plan finds its client by matching email text, and `active` does not mean active

**Proof.**

```php
return $this->belongsTo(User::class, 'user_email', 'email');   // app/Models/Plan.php:47
```

There is no foreign key here — the two tables are joined by comparing email text. `User::plans()` does the same in reverse (`app/Models/User.php:72`). `ExpirePlans` does `User::where('email', $plan->user_email)` (`:69`). `RevenueDistributionService::getClientLocation()` does the same at `:279`. Both `Plan` and `User` have extra code that forces the email to lowercase, because otherwise the match fails.

Meanwhile `plans.active` is `false` on all 11 rows. It does not mean "working right now". It means "the invited person finished signing up". Whether a plan really works is calculated separately — as `active && now is between starting_at and ending_at` in `PlanService::checkPlanStatus()` (`:803`), and again as a different query in `User::activePlans()` (`:77`).

**Why it hurts.** There is nothing protecting the link between a paid plan and its owner. Change a user's email and their plan is orphaned. And a true/false column whose name means the wrong thing has already produced two different definitions of "active" in two files.

**Fix.** A real foreign key `plans.client_person_id`, never empty. A plan nobody has claimed yet is an invitation row holding the email — because that is what it is. Replace `active` with a `status` column: `pending`, `scheduled`, `active`, `expired`, `cancelled`, worked out in one place only.

---

### F10 — Three separate invitation systems

**Proof.**

| Flow | Token | Email | "Accepted?" flag |
|---|---|---|---|
| Staff / agency / shop user | `invitations.token` | `invitations.email` | `invitations.used` |
| Plan for a client | `plans.token` | `plans.user_email` | `plans.active` |
| Agreement with a host | `agreements.token` | `agreements.host_email` | `agreements.accepted` |

Each one works out its own expiry date from `created_at` plus a setting, in four different places: `config('auth.plan_invitation_token_ttl_days', 30)` at `PlanService.php:156` and again at `:180`; `config('auth.agreement_token_ttl_days', 7)` at `AgreementController.php:123` and again at `:187`.

**Why it hurts.** Three code paths to keep secure. Three different expiry policies. And two otherwise clean tables (`plans`, `agreements`) are forced to carry columns that only matter *before* the real thing exists.

**Fix.** One `invitations` table with a `kind` column, a token, an expiry date **stored in the table** instead of calculated four times, and a JSON column for the extra details each kind needs. `plans` and `agreements` lose six columns between them.

---

### F11 — A withdrawal has no record of its own. It is spread across the shares it paid

**Proof.** `revenue_distributions` carries `withdrawn_at` (filled on 1 of 62 rows) and `transfer_reference` (filled on 1 of 62). Its `status` column mixes two unrelated ideas: how much is owed (`pending` 57, `processed` 1) and where a withdrawal request is in its process (`withdrawal_requested` 4). And `processed_at` is empty on all 62 rows, even on the one row that says `processed`.

The whole withdrawal feature (`app/Services/CreditService.php`, `CreditController`, six routes for each role) reads and writes through those three columns.

**Why it hurts.** You cannot answer "how much did we pay this agency in July, for which sales, with which bank reference" — there is no withdrawal row to group by. A part-payment cannot be represented at all. And nothing stops the same share being paid twice.

**Fix.** A `payouts` table: one request, one amount, one status, one bank reference. Plus a `payout_items` table listing which shares each payout covered, with a UNIQUE rule on the share — which makes paying the same share twice impossible. Then the share's own status goes back to meaning only one thing: how much is owed.

---

### F12 — `alfa_module_id` is copied onto eight tables, and the table built to fix that has zero rows

**Proof.** The column sits on `businesses`, `agencies`, `users`, `products`, `plans`, `invitations`, `categories`, and `revenue_distribution_rules`. What I measured:

- `products.alfa_module_id` — **empty on all 48 offers**. Every place that reads it is written as "use the offer's vertical, or else the shop's vertical" (`RevenueDistributionService.php:260`, and in the docs at `Documentation/RevenueDistribution.md:251`). The column exists only to be empty.
- `users.alfa_module_id` — empty on 44%. Only used to carry a vertical through the invitation flow, which `invitations.alfa_module_id` already does.
- `modulables` — **zero rows in both database dumps**, and its id counter has never been used once. It cost five migrations: created as `alfa_zone_assignments`, renamed to `zonables`, renamed to `modulables`, then its columns renamed. The `AlfaModule` model still had five methods for it, and `ModuleAssignmentController` still existed with its routes commented out.

**Why it hurts.** One fact copied eight times, and the copy that gets read first is always empty. Plus a dead idea still carrying model code and a controller.

**Fix.** Keep the vertical on `organizations` (one vertical per company — that is what the data shows), on `plans`, on `categories`, and on `orders`. Offers take it from their shop. Delete it from `products` and `users`. Delete the `modulables` table, its five model methods and `ModuleAssignmentController`. **(Done — see §6.)**

---

### F13 — Two columns that may be empty are used to say what kind of person this is

**Proof.** `people.business_id` is empty on 56% of rows. `people.agency_id` is empty on 78%. In practice only one of the two is ever filled. And the person's real type is on a third table: `users.role`. Nothing stops both being filled at once, and nothing stops a `business_user` having neither.

**Why it hurts.** Every "which company does this person work for?" question means testing two columns for empty **and** checking a role word on a joined table. That combination is written out fresh nine times, across `RevenueDistributionService`, `GeographicLookup`, `InvoiceContext`, `ProductController` and `InvitationController`.

**Fix.** One table: company, person, role, and an owner flag. One row per relationship, nothing empty, and a UNIQUE rule on (company, person). It also supports a person working for two companies — something the current design cannot express at all.

---

### F14 — The MercadoPago connection is five columns that can be half filled

**Proof.** `mp_access_token`, `mp_refresh_token`, `mp_user_id`, `mp_public_key`, `mp_token_expires_at` — all five empty on 61% of shops. They are all empty together, or all filled together, only because the code happens to do it that way. Nothing enforces it. `Business::hasMercadoPagoConnected()` (`app/Models/Business.php:117`) has to test two of them plus an expiry date.

This matters a lot, because per `CLAUDE.md` a shop cannot trade at all without this connection.

**Fix.** A separate small table, one row per company, with every column required. "Connected" then means one simple thing: a row exists and its expiry date is in the future.

---

### F15 — Dead columns, dead values, dead code. All measured

**Columns that are empty on 100% of rows, and that no code fills:**

| Table | Columns |
|---|---|
| `invoices` | the 27 listed in F3 |
| `plans` | `file_id`, `temp_state_id`, `temp_city_id`, `temp_neighborhood_id`, `start_notified_at` |
| `agreements` | `start_date`, `end_date` |
| `people` | `tax_id`, `cbu_cvu` |
| `agencies` | `address` |
| `categories` | `description` |
| `neighborhoods` | `postal_code`, `district` |
| `products` | `alfa_module_id` |
| `revenue_distributions` | `processed_at` |
| `cities`, `states` | `created_at`, `updated_at` |
| `users` | `remember_token` |

Two notes on that list.

`plans.temp_state_id / temp_city_id / temp_neighborhood_id` were added on purpose, by migration `2025_10_03_124629`, to hold the client's location for splitting money. `RevenueDistributionService::getClientLocation()` still has a branch that reads them at `:299`. That branch has never run once. The columns repeat what is already in `people.neighborhood_id`.

`people.tax_id` and `cbu_cvu` are empty today, but they are genuinely needed to pay people. I keep them in the new design — moved onto the company, not the person, because the money is owed to the company, not to whichever employee happens to be linked to it.

**Words in a fixed list that can never happen:** `users.role` allows `tourist` (merged into `client` in September 2024) and `external_user` (feature switched off, per `CLAUDE.md`). Neither appears on any of the 32 users. `market_products.seller_type` allows `client`, but manual selling was removed in January 2025 and all 26 rows say `platform`.

**Columns that always hold the same value:** `agreements.profit` (always true), `categories.is_active` (always true), `cities.nomenclature` (always 1), `purchases.quantity` (always 1), `users.is_new` (always false), plus the five on `invoices` from F3.

**Code nothing can reach, in `RevenueDistributionService`:** `findAllAgenciesWithFallback`, `findAllBusinessesWithFallback`, `findAllHostsWithFallback`, `findAgencyWithFallback`, `findBusinessWithFallback` — nothing calls them. `findAgencyInLocation` and `findBusinessInLocation` are called only by those dead ones. `processPendingDistributions` — nothing calls it. `resolveReceiverPersonIds` has a branch for `marketplace_agent`, which no rule uses and which the admin screen does not even offer.

That was **141 dead lines out of 928**, in the file that decides who gets paid. **(Deleted — see §6.)**

**Ten dead methods on the `Invoice` model.** Found 2026-08-04, not yet deleted:

`getBusinessRevenue`, `getPlatformRevenue`, `getTotalWithTax`, `getEffectiveDiscountPercentage`, `isOverdue`, `isPaid`, `isMarketplacePurchase`, `hasRevenueDistribution`, `getTotalDistributedAmount`, `getDistributionSummary`.

**How I know.** I searched the whole repository — not only `app/`, but Blade email templates and Vue files. Each one appears exactly twice: its own definition, and this document. The single real call anywhere is `isOverdue()` calling `isPaid()`, and `isOverdue()` is itself dead.

**Why Laravel is not calling them behind the scenes.** Laravel auto-calls a model method only when its name ends in `Attribute` — `getBusinessRevenueAttribute()` would run when you write `$invoice->business_revenue`. None of these end in `Attribute`, and `Invoice` has no `$appends` list. So Laravel never touches them. And `InvoiceResource`, which decides what the API returns for an invoice, sends 6 fields — none from these methods. Someone wrote helpers for a screen that was never built.

**One more, missed during the phase 0 cleanup.** `getDistributionSummary()` on `Invoice` exists only to call `RevenueDistributionService::getDistributionSummary()`. Since nothing calls the `Invoice` one, the service one has no live caller either — about 20 more dead lines in `RevenueDistributionService`, kept during phase 0 because `Invoice` appeared to use it. Checking one level up was the step I skipped.

Deleting them is worth more than the line count: four of them read the always-empty columns from the top of F15 through chains like `business_net_amount ?? business_expected_price ?? total_paid`, so this removes four more hidden substitutions from the money code, and it removes the `status` confusion described in F3.

Also dead, and part of the same picture: `Invoice::booted()` is commented out at `app/Models/Invoice.php:95-102`, with a note explaining that revenue distribution must be triggered by hand after the related records exist. That comment is the only remaining trace of the ordering rule, so keep the explanation somewhere before deleting the block.

One warning for later: the same method also has a branch for `reseller`. No rule uses it either — **but the admin screen does offer "Revendedor" as a choice** (`RevenueDistributionRuleController::getOptions()`). So an admin could create such a rule tomorrow. That branch must stay.

---

### F16 — Column types that will cause trouble later

- `states.id` is `smallint` while every other id is `bigint`. So every column pointing at states is `smallint` too (`cities.state_id`, `people.state_id`, `businesses.state_id`, `agencies.state_id`, `plans.temp_state_id`).
- `cities.postal_code` is `smallint`. It cannot hold a leading zero, and it cannot hold Argentina's 8-character CPA codes at all. `neighborhoods.postal_code` is `varchar(255)` for the very same idea (and is empty on every row).
- `mercado_pago_invoices.external_reference` is a text column holding a JSON message, and **that message is the official record of what was sold**. `PaymentProcessingService::extractPaymentReference()` pulls `user_id`, `product_id`, `total_price` and `purchase_context` out of it to build the invoice. A text message that travelled through a payment company should not be the official record of a financial fact.
- `products.file_id` and `plans.file_id` are UNIQUE, so one image can belong to exactly one row. That is not a business rule — it is an accident of how the migration was written.
- `invoices.invoice_id` is a `varchar(255)`. Despite the name, it is not a link to another table — it is a reference code for humans. This is why no line is drawn from it in the current-state picture.

**Fix.** `bigint` for all ids. `postal_code` as text, in one place only. The payment company's message goes into a JSON column for the record, while the real facts live in proper typed columns on the order. No UNIQUE on image links. Rename the reference code to `number`.

---

### F17 — The money split rules are used as settings for the shop catalogue

I list this separately from F8 because the direction is the problem.

`revenue_distribution_rules` is a table about splitting money. But three pieces of code that have nothing to do with money read it to decide **which shops a client can see** (F8).

So changing a payout percentage can change the shop list. And deleting a rule quietly switches a vertical from city-size to zone-size, through the fallback `?? 'zone'`.

That column has been added, deleted, and added again: `2025_09_23_..._add_geographic_fields`, then `2026_05_25_000003_drop_geographic_scope...`, then `2026_06_23_000001_readd_geographic_scope...`. It has never found a stable home, because it was never on the right table.

**Fix.** Move it to `alfa_modules`. The catalogue code reads the vertical. The money code reads the vertical. One column, one owner, no strange dependency between them.

---

### F18 — The migration history explains everything above

This is not a fault in the database. It is the reason the other faults exist. Out of 79 migrations, these pairs cancel each other out:

| Added | Undone by |
|---|---|
| `create_alfa_zone_assignments_table` | renamed twice, then never used at all (zero rows) |
| `add_geographic_fields_to_revenue_distribution_rules` | `drop_geographic_scope...`, then `readd_geographic_scope...` |
| `add_market_markup_to_alfa_modules_table` | `revert_market_markup_changes_to_alfa_modules_table` |
| `add_reseller_markup_amount_to_alfa_modules_table` | the column is no longer there |
| `remove_address_postal_code_from_geographic_entities` | `restore_address_to_agencies_and_businesses` |
| `add_plan_timestamps_to_plans_table` | `drop_plan_date_columns` |
| `add_price_to_alfa_modules` / `remove_price_from_market_products` | the price kept moving between tables |
| three separate `..._invoice_type` widenings | see F4 |

Because no real money has moved in production yet, all of this can be replaced by one clean starting point instead of being carried forward.

---

## 3. The new design

`Documentation/TargetDataModel.dbml` — 26 tables in seven groups. Here is the thinking behind each group.

**Areas (5 tables).** country → state → city → zone → neighborhood, every link required. Every city has at least one zone. This one change removes the most complicated code in the project: four disagreeing sources (F8) become one chain with no fallbacks, no true/false column, and no hand-kept lists.

**People and companies (6 tables).** `people` (a real person, located by one link to a neighborhood), `users` (a login and nothing else), `organizations` (every partner company, with a `kind`: platform, agency, shop or host), a table saying who works for which company and who owns it, a table for where each company gets paid, and a table for the MercadoPago connection. This fixes F6, F7, F13 and F14 at the same time.

**Catalogue (5 tables).** `alfa_modules` gains the city-or-zone setting, and also the "between 7 and 15 offers" limits that are currently written by hand inside a model. `products` becomes `offers` — the name the documentation already uses for it — with a real status, so "published" is a stored fact instead of the result of six query filters. `categories`, the category-offer pivot, and `files` barely change.

**Business relationships (2 tables).** `agreements`, where the partner can never be empty. And `invitations`, the single system for anything not yet accepted (F10).

**Entitlements (2 tables).** `plans`, with a real link to the client and a proper status. And `plan_vouchers`, the table that was missing (F5).

**Money coming in (2 tables).** `orders` — one row per sale, with `kind` and `channel` instead of one confusing word, money in whole cents, and a CHECK rule so the split always adds up. And `payments` — works for any payment company, with the UNIQUE rule that stops double charging. This covers F1, F2, F3 and F4.

**Money going out (4 tables).** `revenue_rules` (percentages in hundredths of a percent, plus start and end dates so changing a rule does not quietly rewrite the past), `revenue_shares` (the money is owed to a company, not to person number 1), and `payouts` + `payout_items` (F11).

### Old table → new table

| Today | New design |
|---|---|
| `agencies`, `businesses` (with hosts faked as shops) | `organizations` (+ a table for MercadoPago) |
| `people.business_id`, `people.agency_id`, `agencies.owner_id`, `users.role` | one "who works for which company" table |
| `people.mp_alias`, `people.tax_id`, `people.cbu_cvu` | `payout_accounts` |
| `products` | `offers` |
| `purchases` + `market_products` | `plan_vouchers` |
| `invoices` (48 columns) | `orders` (25 columns) |
| `mercado_pago_invoices` | `payments` |
| `revenue_distribution_rules` | `revenue_rules` |
| `revenue_distributions` | `revenue_shares` + `payouts` + `payout_items` |
| `alfa_zones` + `cities.alfa_zone` + two hand-written city lists | `zones` (required, at least one per city) |
| `plans.token`/`user_email`/`active`, `agreements.token`/`host_email`/`accepted`, `invitations.used` | one `invitations` table |
| `modulables`, `ModuleAssignmentController` | *deleted* |
| — | new: `countries`, `payouts`, `payout_items`, `plan_vouchers`, the members table |

### Rules the database should enforce by itself

Each rule below must always be true. Today every one of them is guarded only by PHP code. That means a bug — or anyone editing the database by hand — can break it and nothing will complain. Written into the database instead, breaking them becomes impossible: the database refuses to save the row.

1. UNIQUE on (payment company, payment id) in `payments` — a repeated payment message cannot create a second sale.
2. CHECK on `orders`: total paid = shop's part + commission — the split always adds up.
3. UNIQUE on (plan, offer) in `plan_vouchers` — one voucher per offer per plan.
4. UNIQUE on (offer, person who used it) in `plan_vouchers` — one person can use one offer only once.
5. UNIQUE on the share id in `payout_items` — the same share can never be paid twice.
6. UNIQUE on (company, person) in the members table, plus a rule allowing only one owner per company.
7. `neighborhoods.zone_id` never empty, and at least one zone per city — finding a zone never needs a fallback.
8. Every night, check that the shares for each order add up to the order's amount. If not, fail loudly.

**Four more rules, recovered from the deleted tests.** The tests I removed on 2026-08-04 never ran (see §6), but their names recorded four rules that somebody thought were important. None of them is enforced anywhere today:

9. **An agency must not have two agreements with the same partner at the same time.** From the test `it_prevents_duplicate_overlapping_agreements`. A UNIQUE rule on (agency, partner) covers the simple case. Stopping overlapping *date ranges* needs a special PostgreSQL rule called an exclusion constraint, which can compare date ranges instead of single values.
10. **Nobody can withdraw more than they are owed.** From `it_rejects_cash_out_exceeding_available_credit`. In the new design this is impossible by shape: a payout is built from `payout_items`, each pointing at one share, and the UNIQUE rule in item 5 means a share cannot be spent twice. So the total can never be more than what was earned.
11. **Withdrawals pay the oldest earnings first.** From `it_processes_cash_out_with_fifo_logic`. This is not a database rule, it is an ordering choice. I write it down here so it is not lost. It belongs in one function, not spread around.
12. **The percentages in a set of split rules must add up to exactly 100%.** From `it_validates_geographic_rule_percentages`. Today the code checks this **while a payment is being processed**, and throws an error there (`RevenueDistributionService.php:106`). That is far too late — the customer has already paid. With percentages stored as hundredths of a percent, this becomes a check when the admin **saves** the rule. Refuse the bad rule, not the payment.

---

## 4. Suggested order of work

No real money has moved in production yet. So all of this can be done as one clean new starting point (`migrate:fresh`), with no need to convert old data. That makes the order about risk in the **code**, not risk to the data.

| Phase | Work | Fixes |
|---|---|---|
| **0** ✅ | Delete what is provably dead. **Done — see §6.** | F12, F15 |
| **0b** | Finish what phase 0 started. Three deletions, nothing added: (1) the 10 dead `Invoice` methods, the commented `booted()` block, and `RevenueDistributionService::getDistributionSummary()` whose only caller was one of them; (2) the 26 always-empty `invoices` columns **plus the `status` column** — nothing reads any of them and the API sends none of them to any screen; (3) the 7 `?? total_price` fallbacks. | F3, F15 |
| **1** | Areas: add `countries`, add `zones` with at least one per city, make `neighborhoods.zone_id` required, add the city-or-zone setting to `alfa_modules`. Point the three catalogue places and the money code at that one setting. Delete `cities.alfa_zone` and both hand-written city lists. | F8, F17 |
| **2** | People and companies: `organizations`, the members table, the MercadoPago table, the payout accounts table. Hosts become `kind = 'host'`. Fix the owner guessing and the four ways of saying "Alfas". | F6, F7, F13, F14 |
| **3** | `orders` + `payments`, with the UNIQUE rule and the CHECK rule, and money in whole cents. Rewrite the two payment callbacks so the payment row is saved first. **The most valuable phase — do not leave it for later.** | F1, F2, F3, F4, F16 |
| **4** | `plan_vouchers` plus one shared definition of "which offers can this client use". Retire `purchases` and `market_products`. Reduce the three copies to one. | F5 |
| **5** | Real link from plan to client, a proper plan status, and the single `invitations` table. | F9, F10 |
| **6** | `revenue_rules` with percentages in hundredths, shares owed to companies, and `payouts` + `payout_items`. Finish the rewrite in `app/Services/Revenue/` against the new tables, not the old ones. | F11 |

**If you only do one phase, do phase 3.** F1 is the only problem in this whole document that can charge a customer twice.

---

## 5. What I left alone on purpose

- **Laravel's own tables** (`migrations`, `password_reset_tokens`, `personal_access_tokens`, `failed_jobs`) — unchanged, and left out of the new picture.
- **`alfa_modules.market_markup` being 50% on all 5 verticals.** This is a real setting that simply has the same value everywhere today. Not a fault.
- **`purchases.status = 'used'`** (the shop confirming the client actually turned up). A real feature. It becomes a `used_at` date on the voucher.
- **The rewrite already sitting in `app/Services/Revenue/`.** It is a cleaner split of the *current* design, and it is not connected yet (`PaymentProcessingService` still calls the old service). It should be finished against the **new** tables. If it is finished against the old ones, it inherits F3, F4 and F7 exactly as they are.
- **Categories, file storage, the MercadoPago login flow, email templates**, and everything in the Vue layer above the stores. Not part of a database audit.
- **More than one currency — decided against, 2026-08-04.** The owner confirmed Alfas is and will stay ARS-only. `invoices.currency` was dropped, and the new design has no currency column at all: `*_cents` means ARS cents. If that ever changes it needs an exchange-rate table and a fresh decision, not a column.

---

## 6. Cleanup done on 2026-08-04

This was Phase 0, plus the first half of the `total_paid` fix from F3. All of it is on `main` and pushed (`cb630ee..e514967`, 6 commits).

**Be clear about what was NOT done: no column was removed from any table.** Only dead *code* was deleted, and one whole table was dropped (`modulables`, which never held a row). `invoices` still has all 48 of its columns, and 26 of them are still empty on every row. The list of columns to remove is in F15, and the work is phase 0b.

No working feature was touched.

**Why it was safe.** Before deleting anything, I checked that no code in the project can reach it. PHP has two ways to call a method without writing its name: a variable holding the method name, and a feature called reflection. I searched for both. The only place in the whole project that used a variable method name was `ModuleAssignmentController` — and that file was deleted too. Reflection is used nowhere. So a plain text search over the project was enough to be certain.

| What | Why it was dead |
|---|---|
| 9 methods + 1 branch in `RevenueDistributionService` (927 → 753 lines) | The methods were `private`, so only that one file could call them. It did not. |
| `ModuleAssignmentController` (119 lines) | Its 3 routes were already commented out. Nothing else used it. |
| 6 relationship methods on `AlfaModule`, `State`, `City`, `Neighborhood` | Only `ModuleAssignmentController` used them. |
| The `modulables` table (migration `2026_08_04_000001`) | Zero rows in every dump, and its id counter never used once. The migration was tested forwards and backwards. |
| `MarketProductController::store`, its route, and `publishMarketProduct` in `api.js` | The method returned an error on its first line. Nothing in the frontend called it. |
| `MODULE_ASSIGNMENT_REMOVAL_GUIDE.md` | It described how to do this removal. Now done. |
| The whole test setup — 8 test files, `tests/`, `phpunit.xml`, `UserFactory`, and the PHPUnit and Mockery packages | See below. |

**Total: 2 525 lines removed.**

**About the tests — the whole feature is gone, on purpose.** The owner decided not to keep a test suite he does not yet understand, so everything was removed: the 8 test files, the `tests/` folder, `phpunit.xml`, the `Tests\` entry in `composer.json`, `database/factories/UserFactory.php` (nothing calls `::factory()` any more), and the PHPUnit and Mockery packages themselves.

The tests had never run. Not once. `phpunit.xml` pointed them at an SQLite database, but the migration `2025_08_17_202147_make_business_id_nullable_in_agreements_table` uses `dropForeign`, and SQLite cannot do that. So every test that touches the database crashed during setup, before testing anything.

I ran them before deleting: **63 of 65 failed, all for that same single reason.** The 2 that passed were Laravel's own empty examples. So no real coverage was lost — there was none to lose.

Two of the deleted files were testing code that no longer exists: `SaleServiceTest` tested a `SaleService` class that is gone, and `AgreementServiceTest` checked that agreement dates are required — but a later migration made those columns optional, and they are empty on every row.

**If tests are ever wanted again**, two things must happen first, or the same crash comes straight back: fix that `dropForeign` migration (or point the tests at PostgreSQL instead of SQLite), and reinstall PHPUnit with `composer require --dev phpunit/phpunit`. Everything else can be recreated from scratch. `HasFactory` is still declared on 18 models; it is harmless with no factories present.

Until then, changes are checked by hand: `php -l` on changed files, `php artisan route:list`, `npm run build`, and clicking through the affected screens.

The four rules saved from those tests are items 9 to 12 in §3.

### The `total_paid` fix (commit `e514967`)

`invoices.total_paid` is now filled with what MercadoPago says it actually charged (`$payment->transaction_amount`), at all four points where a payment completes:

| Where | Which purchase |
|---|---|
| `PlanService::processClientPayment` | a client buys a plan for themselves |
| `PlanService::processAgentPayment` | an agency sells a plan to a client |
| `PlanService::processHostPayment` | a host buys a plan for a guest |
| `PaymentProcessingService::createInvoiceFromPayment` | a product / voucher purchase |

Six lines in total. Four are the new value in the same array as the other invoice fields. The other two are because the fourth path builds its invoice inside a helper that did not receive the payment object, so the amount is passed in as an argument. No logic changed.

**Still open:** the 7 `?? total_price` fallbacks are still in the code. They now almost never trigger, but they still hide which column is really being used. Delete them.

Old rows do not matter. Every database here is a development instance rebuilt with `migrate:fresh --seed` or re-imported from staging, so there is nothing to preserve and no backfill to write.

The amount is required (`float`) on the product path, and that is correct: both payment paths already refuse anything that is not approved before an invoice is created (`PaymentProcessingService:95`, `PlanService:367`), and an approved MercadoPago payment always carries an amount. There is no case where the amount is missing.

### How to test payments by hand

There is **no local payment bypass**. `Documentation/README.md` lists a `DevPaymentBypass.md`, but that file does not exist. So testing a payment means a real MercadoPago test payment.

Each of the four rows in the table above is a separate purchase you have to make, with a different kind of user. The product purchase is the one worth testing first, because it is the only one where a function signature changed and therefore the only one that can crash.

After each purchase, check the newest invoice:

```bash
ddev psql -c "SELECT id, invoice_type, total_price, total_paid, payment_status
              FROM invoices ORDER BY id DESC LIMIT 3;"
```

`total_paid` must now hold a number, and it should equal `total_price`. Before this fix it was always empty.

**Checked after the cleanup:** every changed PHP file parses with no error; the class loader rebuilt (6 881 classes, nothing missing); all 174 routes still load; the new migration applies, undoes itself, and applies again cleanly; the frontend builds; and a text search finds no leftover mention of anything deleted.
