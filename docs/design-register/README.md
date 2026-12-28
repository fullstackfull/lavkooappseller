# The register of every screen of the management app

One row for everything a person sees as one whole, and how far its new design is. `tool/design_register.dart` reads the
rows from the source of the app and writes this page and the files beside it. Do not write in them by hand.

* `page`: a class whose name ends in Screen or Page, or that a route or a push opens, wherever it lies, and a page that
  takes the place of the one before it without a route.
* `sheet` and `dialog`: what a call opens over a page. Where the call builds a tree without a class of its own, the row has
  the name of the method around the call.
* `frame`: what stands around or before the pages, such as the opening screen, the bar, the maintenance and the update page.
* `section`: a kind of section a merchant can place on a page of the theme.

The key of a row is the file and the class: `lib/…/file.dart#ClassName`. A row says what the screen holds, which old marks it
wears (`old look`), where its code takes another way on an iPhone (`ios`), and `"opened": false` if nothing in the app opens
it. Three states are possible:

* `waits`: it is still composed as it was.
* `composed`: it was composed anew by docs/design-system.md; the row says in a sentence what was done. It wears none of the
  old marks, or says in `keeps` why one of them is right.
* `apart`: there is nothing to compose; the row says why.

## How to use it

```
dart run tool/design_register.dart build
dart run tool/design_register.dart list [family]
dart run tool/design_register.dart composed "<key>" "<what was composed>" [--keeps="<why an old mark is right>"]
dart run tool/design_register.dart apart "<key>" "<why there is nothing to compose>"
dart run tool/design_register.dart waits "<key>"
dart run tool/design_register.dart count
```

`build` keeps what people wrote. Run it after a screen was added, renamed or taken away.
`test/every_screen_is_in_the_design_register_test.dart` fails when a screen has no row, when a row says too much, and when
more screens wait than before.

## What it does not see

The register reads names in the source. It has no row for what the phone or another company draws: the launch picture of the
system, the questions of the system for a permission, the pages of a bank or of a sign-in service. A menu, a list that folds
out of a field and a short message at the edge of the screen belong to the page they stand on. A page that is opened out of a
variable has its row by its name, but the row does not say who opens it.

## The figures

| Kind | Waits | Composed | Apart | All |
|---|---|---|---|---|
| dialog | 28 | 1 | 0 | 29 |
| frame | 8 | 1 | 0 | 9 |
| page | 155 | 0 | 0 | 155 |
| sheet | 56 | 8 | 0 | 64 |
| **all** | 247 | 10 | 0 | 257 |

3 of them are opened by nothing in the app.

| Family | Waits | Composed | Apart | All |
|---|---|---|---|---|
| [action_center](action_center.json) | 2 | 0 | 0 | 2 |
| [addProduct](addProduct.json) | 4 | 0 | 0 | 4 |
| [ai](ai.json) | 3 | 0 | 0 | 3 |
| [auth](auth.json) | 9 | 0 | 0 | 9 |
| [automation](automation.json) | 4 | 0 | 0 | 4 |
| [bank_info](bank_info.json) | 2 | 0 | 0 | 2 |
| [barcode](barcode.json) | 1 | 0 | 0 | 1 |
| [brand_claims](brand_claims.json) | 2 | 0 | 0 | 2 |
| [bulk_jobs](bulk_jobs.json) | 4 | 0 | 0 | 4 |
| [chat](chat.json) | 4 | 0 | 0 | 4 |
| [clearance_sale](clearance_sale.json) | 5 | 0 | 0 | 5 |
| [control_tower](control_tower.json) | 1 | 0 | 0 | 1 |
| [coupon](coupon.json) | 3 | 0 | 0 | 3 |
| [dashboard](dashboard.json) | 1 | 1 | 0 | 2 |
| [delivery_man](delivery_man.json) | 15 | 0 | 0 | 15 |
| [emergency_contract](emergency_contract.json) | 2 | 0 | 0 | 2 |
| [finance_control](finance_control.json) | 1 | 0 | 0 | 1 |
| [home](home.json) | 1 | 1 | 0 | 2 |
| [inventory](inventory.json) | 2 | 0 | 0 | 2 |
| [language](language.json) | 1 | 0 | 0 | 1 |
| [maintenance](maintenance.json) | 1 | 0 | 0 | 1 |
| [menu](menu.json) | 3 | 0 | 0 | 3 |
| [more](more.json) | 1 | 0 | 0 | 1 |
| [notification](notification.json) | 2 | 0 | 0 | 2 |
| [order](order.json) | 4 | 0 | 0 | 4 |
| [order_details](order_details.json) | 4 | 0 | 0 | 4 |
| [order_edit](order_edit.json) | 2 | 0 | 0 | 2 |
| [platform_admin](platform_admin.json) | 61 | 1 | 0 | 62 |
| [platform_offers](platform_offers.json) | 4 | 0 | 0 | 4 |
| [pos](pos.json) | 17 | 0 | 0 | 17 |
| [product](product.json) | 7 | 1 | 0 | 8 |
| [product_details](product_details.json) | 8 | 0 | 0 | 8 |
| [profile](profile.json) | 2 | 0 | 0 | 2 |
| [refund](refund.json) | 4 | 0 | 0 | 4 |
| [reports](reports.json) | 3 | 0 | 0 | 3 |
| [restock](restock.json) | 4 | 0 | 0 | 4 |
| [returns](returns.json) | 4 | 0 | 0 | 4 |
| [review](review.json) | 5 | 0 | 0 | 5 |
| [security](security.json) | 5 | 0 | 0 | 5 |
| [seller_center](seller_center.json) | 6 | 0 | 0 | 6 |
| [settings](settings.json) | 4 | 0 | 0 | 4 |
| [shared](shared.json) | 6 | 6 | 0 | 12 |
| [shipping](shipping.json) | 3 | 0 | 0 | 3 |
| [shop](shop.json) | 8 | 0 | 0 | 8 |
| [splash](splash.json) | 1 | 0 | 0 | 1 |
| [statement](statement.json) | 1 | 0 | 0 | 1 |
| [storefront](storefront.json) | 1 | 0 | 0 | 1 |
| [transaction](transaction.json) | 2 | 0 | 0 | 2 |
| [update](update.json) | 1 | 0 | 0 | 1 |
| [vat_management](vat_management.json) | 5 | 0 | 0 | 5 |
| [wallet](wallet.json) | 1 | 0 | 0 | 1 |
