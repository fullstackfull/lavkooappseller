# The seller app in LAVKOO Signature Glass: where it stands

Branch `feature/lavkoo-seller-signature-glass`, on top of the fix of pull request 32. Not merged, not released. The version, the minimum version, the package and bundle names are as they were.

"Before" is `05c7655` (`main`) with the fix `187ff33`.

## What changed

The layout of the pages, not only their colours. What a seller needs first stands first, the act of a page is in one bar at its foot, and everything that is chosen or filled in opens in a sheet.

| Part | What is different |
|---|---|
| Home | one dark panel with the balance and the state of the shop, shortcuts, the orders on their way on one line, a floating bar of five places |
| Orders | grouped by day with the customer, the amount and the state; an order opens with its total and how far it has come |
| Point of sale | a shelf of products that keeps its place, the bill one tap away, held bills, customer and payment in sheets, credit sale, receipt and printing in their old order of steps |
| Products | search, state and stock on the list; adding a product is three steps with one bar; details, stock, restock, clearance, barcodes, reviews, coupons |
| Many at once | bulk edit, progress and result, brands, rules of automation |
| Refunds and returns | the amount and the state first, the act at the foot, a question before it |
| Money | wallet, statement, transactions, reports, price control, bank, tax |
| Shop | profile, pause and holiday, payment details, delivery, delivery men and their cash, contacts, messages, notifications |
| Seller centre | scorecard, analytics, verification, payouts, team, roles, keys and log, control tower, action centre |
| Entry | language, sign in, registering, code, new password, update, maintenance |
| Platform admin | a bar of five places, a sheet of every part, cards of large figures, one kind of row for shops, orders, goods and returns |

Glass is used where little is read: the bar at the top and at the foot, and the panel of the home page. Lists, forms, amounts and the point of sale lie on solid ground.

**The platform admin stays apart from the seller**: its own session, its own token store, its own requests. Levels 1 and 2 are what they were, level 3 stays closed. No permission and no way of signing in was changed; `platform_admin_isolation_test` and `platform_admin_source_rules_test` hold it so.

## Pictures

Drawn from the app itself against a sample shop, "Before" from the commit named above.

| | |
|---|---|
| Home, orders, report, action centre | ![](screenshots/before-after-home-orders.webp) |
| Point of sale, products, new product, coupons | ![](screenshots/before-after-till-products.webp) |
| Wallet, statement, refunds, shop | ![](screenshots/before-after-money-shop.webp) |
| More, notifications, delivery, settings | ![](screenshots/before-after-more.webp) |
| Dark | ![](screenshots/dark.webp) |
| Platform admin, levels 1 and 2 | ![](screenshots/platform-admin.webp) |
| Platform admin, daily management and theme drafts (F-036, F-037) | ![](screenshots/platform-admin-daily.webp) |
| Platform admin: sales of a market, a banner's picture, a market's first design, ready-made sections | ![](screenshots/platform-admin-owner-additions.webp) |
| The owner at work, from the sign-in to the sign-out | [platform-admin-film.mp4](screenshots/platform-admin-film.mp4) |

## Nothing is lost

[FEATURE_PRESERVATION.md](FEATURE_PRESERVATION.md) lists, for every feature, its pages, sheets, actions, fields, server addresses, permissions and words before and now. `test/no_feature_is_lost_test.dart` compares the source with
the inventory of the first commit and names whatever is no longer reached. What moved to another file is in `movedTo` of `tool/feature_inventory.dart`, each with its reason.

Four small differences in behaviour, all of them where the app failed or hid something before:

* a letter in the discount of a clearance sale, and an empty number of barcodes, are not accepted; both used to stop the page with an error;
* the list of a clearance sale loads its next pages;
* the waiting circle of "one less" in an order cannot be dismissed, as that of "one more" could not;
* the sheet of the stock no longer runs out of its place when the number is long (`K-16.4-D6`).

## How it was tested

| What | Result |
|---|---|
| Whole suite with storefronts on | 2,924 passed, 16 skipped as before, none failed |
| Analyzer | no error, no warning, fewer remarks than the baseline allows |
| Words | every key used exists in both languages |
| Look | `signature_glass_look_test.dart`: contrast in light and dark, size of what is pressed, one source of colours |
| Pages | drawn by `tool/draw_the_app_test.dart` and `tool/draw_the_platform_admin_test.dart` against a server of this machine, in Arabic and English, light and dark, and read one by one |

The daily management is drawn by `tool/draw_the_daily_management_test.dart`: the app's own screens, repositories and HTTP client over a backend of this machine with synthetic data. It is a drawing of Flutter's
test engine, not a phone.

The film is made by `tool/film_the_platform_owner_test.dart` and `tool/join_the_film.py`: the whole app from its first page over the same server. The owner signs in with a password and the code of an
authenticator, reads what each market sold in its own currency, looks at the steps of an order, hides a product (the server asks for the code again) and shows it, gives a banner another picture, looks at a coupon
that waits and at the support issues, and drafts the theme: the picture and the words of a slide, the order of the sections, the preview, and the last step taken back. Every page is what
the server answered; the preview is the page of the shop at the address the app hands to the phone's browser, taken with Chromium. The coloured cross is the test engine's mark of a finger. Long waits are
shortened, and the time waited for a new code is left out. The shop is a test shop: companies, orders, customers and the coupon are samples. Of a support issue the app shows the subject, the kind and the
priority, and no word a customer wrote.

The other suites, with storefronts off and with the platform admin on, and the Android build run in the CI of the pull request.

## What was not tested

* **No real phone.** The camera of the barcode reader, a Bluetooth printer and the glass on a weak phone need one.
* **No iOS build.** It needs macOS and the owner's signing.
* Arabic was written with care and read by no native reader yet.
* A few places were never drawn, because the sample shop has nothing for them: the viewer of pictures and films, the strip of picked files, the reply to a review, clearance with set hours.

## Faults of before, found on the way and left alone

They are not of the look, so none was changed here. Each needs a decision and a change of its own.

**Money and orders**

* After approving a refund the list goes to "pending", and after rejecting it to "approved" (`refund_controller.dart`).
* The discount of a whole refund is read with the kind of discount of one product (`refund_details_widget.dart`).
* The top of a price range of a product on clearance uses the wrong kind of discount (`edit _product_bottomsheet.dart`).
* The tax report asks for its first page again and again, and stops when no date was chosen.
* The setting "minimum order" opens with the amount of free delivery in it.
* The label of the unit price says ($) in every market.
* The delivery cost of many categories is sent once more for every category.

**Products**

* When prices of the choices are made, the description is sent in the place of the language.
* A search tag is compared with the whole list at once, and the tag "php" is refused.
* An answer without attributes stops the page of a new product.
* The unit menu of a discount changes over, whichever line is chosen.

**Clearance, coupons, reviews**

* An empty end time is not noticed, because the start time is asked twice; saved hours cannot be read in Arabic.
* Opening a coupon to change it does not bring back its kind.
* The filter of reviews looks at one customer and sends another; the bars beside the stars are not shares.

**Shop and people**

* The family name of the profile is read from the field of the first name.
* "Reset" of a payment method does nothing, and deleting one asks nothing.
* The code of a country starts at +880, and a refusal of a new contact is not said.
* Every notification says that the theme was updated.

**Requests**

* The shop page and the list of refunds ask the server again at every redraw, and three pages tell their listeners while they are being built, which only a debug build reports.
