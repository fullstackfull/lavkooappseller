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
wears (`old look`), where its code goes one way on an iPhone and another on Android (`ios`), and `"opened": false` if nothing
in the app opens it. Three states are possible:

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
dart run tool/design_register.dart shared
dart run tool/design_register.dart count
```

`build` keeps what people wrote, but a screen with another name or in another file begins again at `waits`. Run it after a
screen was added, renamed, changed or taken away, and after two branches were brought together.
`test/every_screen_is_in_the_design_register_test.dart` fails when a screen has no row, when a row or this page says what is
no longer so, when something is opened that cannot be named, and when more screens wait than before. Its number
`waitingAtMost` is taken down with every screen that was composed.

## What it does not see

The register reads names in the source. It has no row for what the phone or another company draws: the launch picture of the
system, the questions of the system for a permission, the pages of a bank or of a sign-in service. A menu, a list that folds
out of a field, a tab whose class is not named a page and a short message at the edge of the screen belong to the page they
stand on. What a screen leaves to a controller, such as where a file is stored on an iPhone, is not in its row.

These places open something out of a variable or lay something over the page. `ThisApp.unnamed` says what it is, and the test
asks for a word on every new one:

* `lib/features/action_center/widgets/insight_action_handler.dart#open`: the page where a matter is put right; _pageOf beside it names them, and each has its row.
* `lib/features/addProduct/screens/add_product_tab_view_screen.dart#_open`: a chapter of the product; ProductChapter.page names the five, and each has its row.
* `lib/features/addProduct/widgets/product_chapters.dart#openInstead`: a chapter of the product; ProductChapter.page names the five, and each has its row.
* `lib/features/dashboard/widgets/setup_steps_sheet_widget.dart#_open`: the page of a step of the setup; _pageOf beside it names them, and each has its row.
* `lib/features/pos/controllers/barcode_scan_controller.dart#_askWhichProduct`: the list of the products, ProductListMenuScreen, which the controller is given.
* `lib/features/splash/screens/splash_screen.dart#_enter`: the page a notice is about; NotificationScreens names them, and each has its row.
* `lib/notification/my_notification.dart#open`: the page a notice or a link is about; NotificationScreens names them, and each has its row.

## The shared parts

A part that many screens share belongs to none of them and has no row. The register finds old marks in these, so a screen
that shows one may look old although its own row is clean. Whether a mark is right there, such as a button that can hold a
picture, has to be looked at. `shared` tells how often each mark stands there and how many screens show the part.

| Part | Old look |
|---|---|
| `lib/common/basewidgets/custom_button_widget.dart#CustomButtonWidget` | old sizes |
| `lib/common/basewidgets/custom_image_widget.dart#CustomImageWidget` | picture files |
| `lib/common/basewidgets/lavkoo_logo_widget.dart#LavkooLogoWidget` | picture files |
| `lib/common/basewidgets/media_fits/media_fits_text_widget.dart#MediaFitsTextWidget` | old letters |
| `lib/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart#CustomPasswordTextFieldWidget` | picture files |
| `lib/common/basewidgets/textfeild/custom_text_feild_widget.dart#CustomTextFieldWidget` | picture files |

## What nothing shows any more

Neither the app nor a screen of the register uses these widgets. They have no row, for there is nobody who could see them.

* `lib/common/basewidgets/bottom_sheet_topbar_widget.dart#BottomSheetTopBarWidget`
* `lib/common/basewidgets/confirmation_dialog_widget.dart#ConfirmationDialogWidget`
* `lib/common/basewidgets/custom_asset_image_widget.dart#CustomAssetImageWidget`
* `lib/common/basewidgets/custom_bottom_sheet_widget.dart#CustomBottomSheetWidget`
* `lib/common/basewidgets/custom_confirmation_dialog_widget.dart#CustomConfirmationDialogWidget`
* `lib/common/basewidgets/custom_confirmation_dialog_widget.dart#RichDescriptionWidget`
* `lib/common/basewidgets/custom_container_widget.dart#CustomContainerWidget`
* `lib/common/basewidgets/custom_date_picker_widget.dart#CustomDatePickerWidget`
* `lib/common/basewidgets/custom_date_range_picker_widget.dart#CustomDateRangePickerWidget`
* `lib/common/basewidgets/custom_dialog_widget.dart#Rotation3DTransition`
* `lib/common/basewidgets/custom_directionality_widget.dart#CustomDirectionalityWidget`
* `lib/common/basewidgets/custom_divider_widget.dart#CustomDividerWidget`
* `lib/common/basewidgets/custom_drop_down_item_widget.dart#CustomDropDownItemWidget`
* `lib/common/basewidgets/custom_field_with_title_widget.dart#CustomFieldWithTitleWidget`
* `lib/common/basewidgets/custom_header_widget.dart#CustomHeaderWidget`
* `lib/common/basewidgets/custom_search_widget_widget.dart#CustomSerachWidget`
* `lib/common/basewidgets/dropdown_decorator_widget.dart#DropdownDecoratorWidget`
* `lib/common/basewidgets/horizontal_loader.dart#HorizontalLoader`
* `lib/common/basewidgets/image_diaglog_widget.dart#ImageDialogWidget`
* `lib/common/basewidgets/order_shimmer_widget.dart#OrderShimmerWidget`
* `lib/common/basewidgets/product_shimmer_widget.dart#ProductShimmerWidget`
* `lib/common/basewidgets/product_widget.dart#ProductWidget`
* `lib/common/basewidgets/see_more_button_widget.dart#SeeMoreButtonWidget`
* `lib/common/basewidgets/textfeild/guideline_warning_widget.dart#GuidelineWarningWidget`
* `lib/common/basewidgets/title_row_widget.dart#TimerBox`
* `lib/common/basewidgets/title_row_widget.dart#TitleRowWidget`
* `lib/features/home/screens/home_page_screen.dart#TutorialFlowDialogWidget`
* `lib/features/product/widgets/product_head_widget.dart#ProductHeadWidget`
* `lib/features/shop/widgets/shop_product_card_widget.dart#DiscountTagWidget`

## The figures

| Kind | Waits | Composed | Apart | All |
|---|---|---|---|---|
| dialog | 0 | 4 | 0 | 4 |
| frame | 0 | 9 | 0 | 9 |
| page | 1 | 154 | 0 | 155 |
| sheet | 4 | 95 | 0 | 99 |
| **all** | 5 | 262 | 0 | 267 |

5 of them are opened by nothing in the app.

| Family | Waits | Composed | Apart | All |
|---|---|---|---|---|
| [action_center](action_center.json) | 0 | 2 | 0 | 2 |
| [addProduct](addProduct.json) | 0 | 6 | 0 | 6 |
| [ai](ai.json) | 0 | 3 | 0 | 3 |
| [auth](auth.json) | 0 | 8 | 0 | 8 |
| [automation](automation.json) | 0 | 3 | 0 | 3 |
| [bank_info](bank_info.json) | 0 | 2 | 0 | 2 |
| [barcode](barcode.json) | 0 | 1 | 0 | 1 |
| [brand_claims](brand_claims.json) | 0 | 2 | 0 | 2 |
| [bulk_jobs](bulk_jobs.json) | 0 | 4 | 0 | 4 |
| [chat](chat.json) | 0 | 4 | 0 | 4 |
| [clearance_sale](clearance_sale.json) | 0 | 6 | 0 | 6 |
| [control_tower](control_tower.json) | 0 | 2 | 0 | 2 |
| [coupon](coupon.json) | 0 | 3 | 0 | 3 |
| [dashboard](dashboard.json) | 0 | 2 | 0 | 2 |
| [delivery_man](delivery_man.json) | 0 | 15 | 0 | 15 |
| [emergency_contract](emergency_contract.json) | 0 | 2 | 0 | 2 |
| [finance_control](finance_control.json) | 0 | 1 | 0 | 1 |
| [home](home.json) | 0 | 2 | 0 | 2 |
| [inventory](inventory.json) | 0 | 2 | 0 | 2 |
| [language](language.json) | 0 | 1 | 0 | 1 |
| [maintenance](maintenance.json) | 0 | 1 | 0 | 1 |
| [menu](menu.json) | 0 | 2 | 0 | 2 |
| [more](more.json) | 0 | 1 | 0 | 1 |
| [notification](notification.json) | 0 | 2 | 0 | 2 |
| [order](order.json) | 0 | 7 | 0 | 7 |
| [order_details](order_details.json) | 0 | 6 | 0 | 6 |
| [order_edit](order_edit.json) | 0 | 4 | 0 | 4 |
| [platform_admin](platform_admin.json) | 0 | 65 | 0 | 65 |
| [platform_offers](platform_offers.json) | 0 | 4 | 0 | 4 |
| [pos](pos.json) | 0 | 16 | 0 | 16 |
| [product](product.json) | 0 | 9 | 0 | 9 |
| [product_details](product_details.json) | 5 | 1 | 0 | 6 |
| [profile](profile.json) | 0 | 2 | 0 | 2 |
| [refund](refund.json) | 0 | 5 | 0 | 5 |
| [reports](reports.json) | 0 | 4 | 0 | 4 |
| [restock](restock.json) | 0 | 3 | 0 | 3 |
| [returns](returns.json) | 0 | 5 | 0 | 5 |
| [review](review.json) | 0 | 4 | 0 | 4 |
| [security](security.json) | 0 | 10 | 0 | 10 |
| [seller_center](seller_center.json) | 0 | 6 | 0 | 6 |
| [settings](settings.json) | 0 | 5 | 0 | 5 |
| [shared](shared.json) | 0 | 9 | 0 | 9 |
| [shipping](shipping.json) | 0 | 2 | 0 | 2 |
| [shop](shop.json) | 0 | 8 | 0 | 8 |
| [splash](splash.json) | 0 | 1 | 0 | 1 |
| [statement](statement.json) | 0 | 1 | 0 | 1 |
| [storefront](storefront.json) | 0 | 1 | 0 | 1 |
| [transaction](transaction.json) | 0 | 2 | 0 | 2 |
| [update](update.json) | 0 | 1 | 0 | 1 |
| [vat_management](vat_management.json) | 0 | 3 | 0 | 3 |
| [wallet](wallet.json) | 0 | 1 | 0 | 1 |
