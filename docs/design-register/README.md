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

* `lib/features/dashboard/widgets/setup_steps_sheet_widget.dart#_open`: the page of a step of the setup; _pageOf beside it names them, and each has its row.
* `lib/features/pos/controllers/barcode_scan_controller.dart#_askWhichProduct`: the list of the products, ProductListMenuScreen, which the controller is given.
* `lib/features/splash/screens/splash_screen.dart#initCall`: the page a notice is about; NotificationScreens names them, and each has its row.
* `lib/notification/my_notification.dart#open`: the page a notice or a link is about; NotificationScreens names them, and each has its row.

## The shared parts

A part that many screens share belongs to none of them and has no row. The register finds old marks in these, so a screen
that shows one may look old although its own row is clean. Whether a mark is right there, such as a button that can hold a
picture, has to be looked at. `shared` tells how often each mark stands there and how many screens show the part.

| Part | Old look |
|---|---|
| `lib/common/basewidgets/attribute_view_widget.dart#AttributeViewWidget` | old letters, plain controls |
| `lib/common/basewidgets/attribute_view_widget.dart#AttributePricingWidget` | old letters |
| `lib/common/basewidgets/custom_app_bar_widget.dart#CustomAppBarWidget` | plain controls |
| `lib/common/basewidgets/custom_button_widget.dart#CustomButtonWidget` | old sizes |
| `lib/common/basewidgets/custom_button_widget.dart#_Working` | plain waiting |
| `lib/common/basewidgets/custom_date_picker_widget.dart#CustomDatePickerWidget` | old letters, picture files |
| `lib/common/basewidgets/custom_image_widget.dart#CustomImageWidget` | picture files |
| `lib/common/basewidgets/discount_text_field_widget.dart#ProductDiscountTextFieldWidget` | old letters, old sizes, colours of the old theme, picture files, plain controls |
| `lib/common/basewidgets/dropdown_decorator_widget.dart#DropdownDecoratorWidget` | old letters |
| `lib/common/basewidgets/lavkoo_logo_widget.dart#LavkooLogoWidget` | picture files |
| `lib/common/basewidgets/lazy_paginated_list_view.dart#LazyPaginatedListView` | colours of the old theme, plain waiting |
| `lib/common/basewidgets/media_fits/media_fits_text_widget.dart#MediaFitsTextWidget` | old letters |
| `lib/common/basewidgets/paginated_list_view_widget.dart#PaginatedListViewWidget` | plain waiting |
| `lib/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart#CustomPasswordTextFieldWidget` | old letters, colours of the old theme, picture files |
| `lib/common/basewidgets/textfeild/custom_text_feild_widget.dart#CustomTextFieldWidget` | old letters, old sizes, colours of the old theme, picture files |

## What nothing shows any more

Neither the app nor a screen of the register uses these widgets. They have no row, for there is nobody who could see them.

* `lib/common/basewidgets/bottom_sheet_topbar_widget.dart#BottomSheetTopBarWidget`
* `lib/common/basewidgets/custom_asset_image_widget.dart#CustomAssetImageWidget`
* `lib/common/basewidgets/custom_bottom_sheet_widget.dart#CustomBottomSheetWidget`
* `lib/common/basewidgets/custom_container_widget.dart#CustomContainerWidget`
* `lib/common/basewidgets/custom_date_range_picker_widget.dart#CustomDateRangePickerWidget`
* `lib/common/basewidgets/custom_divider_widget.dart#CustomDividerWidget`
* `lib/common/basewidgets/custom_field_with_title_widget.dart#CustomFieldWithTitleWidget`
* `lib/common/basewidgets/custom_header_widget.dart#CustomHeaderWidget`
* `lib/common/basewidgets/custom_search_widget_widget.dart#CustomSerachWidget`
* `lib/common/basewidgets/horizontal_loader.dart#HorizontalLoader`
* `lib/common/basewidgets/order_shimmer_widget.dart#OrderShimmerWidget`
* `lib/common/basewidgets/product_shimmer_widget.dart#ProductShimmerWidget`
* `lib/common/basewidgets/product_widget.dart#ProductWidget`
* `lib/common/basewidgets/see_more_button_widget.dart#SeeMoreButtonWidget`
* `lib/common/basewidgets/textfeild/guideline_warning_widget.dart#GuidelineWarningWidget`
* `lib/common/basewidgets/title_row_widget.dart#TimerBox`
* `lib/common/basewidgets/title_row_widget.dart#TitleRowWidget`
* `lib/features/addProduct/widgets/add_product_title_bar.dart#AddProductTitleBar`
* `lib/features/addProduct/widgets/author_publishing_widget.dart#SelectAuthorPublishing`
* `lib/features/auth/widgets/login_background.dart#LoginBackground`
* `lib/features/home/screens/home_page_screen.dart#TutorialFlowDialogWidget`
* `lib/features/order/widgets/icon_with_text_row_widget.dart#IconWithTextRowWidget`
* `lib/features/order_edit/widgets/add_to_cart_bootm_sheet.dart#BottomCartWidget`
* `lib/features/pos/widgets/customer_shimmer_widget.dart#CustomerShimmer`
* `lib/features/product/widgets/product_price_range_widget.dart#ProductPriceRangeWidget`
* `lib/features/product/widgets/quantity_change_dialog_widget.dart#QuantityUpdateDialogWidget`
* `lib/features/product/widgets/top_most_product_card_widget.dart#DiscountTagWidget`
* `lib/features/refund/widgets/refund_pricing_calculation_item_widget.dart#ProductCalculationItemWidget`
* `lib/features/reports/widgets/report_widgets.dart#ReportCardWidget`
* `lib/features/reports/widgets/report_widgets.dart#ReportMetricWidget`
* `lib/features/shop/screens/vacation_mode_setup_screen.dart#TitledBorder`
* `lib/features/shop/widgets/animated_floating_button_widget.dart#ScrollingFabAnimated`
* `lib/features/shop/widgets/product_and_review_title_selection_widget.dart#ProductAndReviewSelectionWidget`
* `lib/features/shop/widgets/shop_information_widget.dart#ShopInfoMenu`
* `lib/features/shop/widgets/shop_information_widget.dart#ShopInformationWidget`
* `lib/features/shop/widgets/shop_product_card_widget.dart#DiscountTagWidget`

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
