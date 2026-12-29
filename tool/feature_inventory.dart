// What the app lets a seller or a platform admin do, read out of its source: for each feature the
// words it shows, the pages it opens, the controller methods it calls, the server addresses it uses
// and the permissions it asks for.
//
// `test/no_feature_is_lost_test.dart` compares it with `test/feature_baseline.json`, taken before the
// screens were redesigned, so a button that disappears with a new layout fails there by name.
//
//   dart run tool/feature_inventory.dart            prints the inventory
//   dart run tool/feature_inventory.dart --matrix   writes docs/FEATURE_PRESERVATION.md
import 'dart:convert';
import 'dart:io';

/// What was moved on purpose, and the feature it is in now.
const Map<String, String> movedTo = <String, String>{
  // The page of the shop on the website, opened from a notice and from the shop itself.
  'notification/address/baseUrl': 'shop',
  // The card of a product in the list, its four actions and the question before deleting it: they
  // stood in the shop feature and only the product list ever used them.
  'shop/action/deleteProduct': 'product',
  'shop/action/getSellerProductList': 'product',
  'shop/action/setBarCodeQuantity': 'product',
  'shop/page/BarCodeGenerateScreen': 'product',
  'shop/page/ProductDetailsScreen': 'product',
  'shop/sheet/ConfirmationDialogWidget': 'product',
  'shop/word/approved': 'product',
  'shop/word/are_you_sure_want_to_delete_this_product': 'product',
  'shop/word/denied': 'product',
  'shop/word/new_request': 'product',
  'shop/word/product_type': 'product',
  // Was only in a layout of that card that no page showed; the page of the product has it.
  'shop/word/see_preview': 'product_details',
  // The way to all of them is now the link every section of the home page has.
  'action_center/word/view_all': 'shared',
  'wallet/word/view_all': 'shared',
  // A filter that names no day asks for none; the calendar it opens is the kit's, and asks.
  'order_details/word/select_date': 'shared',
  // A page with nothing on it says so, and what to do about it, with LavkooEmptyWidget.
  'action_center/page/NoDataScreen': 'shared',
  'chat/page/NoDataScreen': 'shared',
  'settings/page/NoDataScreen': 'shared',
  // The three ways to charge for delivery are one page, which the profile opens as the settings do.
  'profile/page/CategoryWiseShippingScreen': 'shipping',
  'profile/page/OrderWiseShippingScreen': 'shipping',
  'shipping/word/shipping_method_deleted_successfully': 'settings',
  'shipping/word/shipping_method_updated_successfully': 'settings',
  'shipping/page/NoDataScreen': 'shared',
  'vat_management/page/NoDataScreen': 'shared',
  'delivery_man/page/NoDataScreen': 'shared',
  'emergency_contract/page/NoDataScreen': 'shared',
  'seller_center/page/NoDataScreen': 'shared',
  'chat/word/search': 'shared',
  'notification/page/NoDataScreen': 'shared',
  'review/page/NoDataScreen': 'shared',
  'bulk_jobs/page/NoDataScreen': 'shared',
  'brand_claims/page/NoDataScreen': 'shared',
  'reports/page/NoDataScreen': 'shared',
  'statement/page/NoDataScreen': 'shared',
  'transaction/page/NoDataScreen': 'shared',
  'wallet/page/NoDataScreen': 'shared',
  // The question before something that cannot be taken back is asked in LavkooAskWidget.
  'security/word/cancel': 'shared',
  'automation/word/cancel': 'shared',
  // Two buttons whose word meant something else where it is still used: the one is "add a product" and
  // the other takes from the stock. They say what they add and whom they remove now.
  'settings/word/add_new': 'product',
  'security/word/remove': 'inventory',
  // The account a rider is paid into is the same card his own page has, with the same names.
  'delivery_man/word/account_holder': 'bank_info',
  'delivery_man/word/account_number': 'bank_info',
  'delivery_man/word/branch_name': 'bank_info',
  // The days a list is narrowed to are chosen and cleared in LavkooDaysWidget.
  'statement/word/any_date': 'shared',
  'shop/word/click_to_add': 'shared',
  'addProduct/word/click_to_add': 'shared',
  'transaction/word/clear_filter': 'shared',
  // LavkooSheetWidget has the head of a sheet.
  'transaction/sheet/BottomSheetTopBarWidget': 'shared',
  // The button that has the assistant write a part of the product form stands beside the assistant, which is
  // also asked from there to begin the whole form.
  'addProduct/word/generating': 'ai',
  'addProduct/sheet/AiGeneratorBottomSheet': 'ai',
  'addProduct/word/tap_next_to_automatically_generate': 'ai',
  // Its suggestions stand on a slip in the chapter they belong to and are written into the form from there.
  'ai/action/addAiAttribute': 'addProduct',
  'ai/action/addAiColorVariation': 'addProduct',
  'ai/action/setAIProductVatTax': 'addProduct',
  'ai/action/setDiscountTypeIndex': 'addProduct',
  'ai/action/toggleMultiply': 'addProduct',
  'ai/action/updateMetaSeoInfo': 'addProduct',
  // Its keywords are written in the same field as the tags of a product.
  'ai/word/add': 'addProduct',
  // How many there are is corrected from the sheet of the stock, and the lists of the goods that run out and of
  // those that are asked for are read again from there.
  'addProduct/word/quantity_updated_successfully': 'restock',
  'addProduct/action/getRestockProductList': 'restock',
  'addProduct/action/getStockOutProductList': 'restock',
  // The options of a product and what each kind costs were written in a part that only its form used.
  'shared/word/price': 'addProduct',
  'shared/word/variation_wise_price': 'addProduct',
  'shared/action/addVariant': 'addProduct',
  'shared/action/calculateVariationQuantity': 'addProduct',
  'shared/action/removeVariant': 'addProduct',
  'shared/action/toggleAttribute': 'addProduct',
  // The list of products listened to its own scrolling to take the add button off its last row. The button stands at the head of
  // the list now and covers none of them; the shared paged list hears where the list ends.
  'product/action/addListener': 'shared',
  // The list of coupons listened to its own scrolling to take the add button off the last coupon. The
  // button has a bar of its own now, and only the shared paged list still has to listen.
  'coupon/action/addListener': 'shared',
  // A product that a search found, or that a sale or an order holds, is written by one head: its picture,
  // its category, its brand and its stock.
  'clearance_sale/word/category': 'product',
  'clearance_sale/word/brand': 'product',
  'clearance_sale/word/stock': 'product',
  'order_edit/word/category': 'product',
  'order_edit/word/brand': 'product',
  'order_edit/word/stock': 'product',
  // The page that changes an order is called that, with the number of the order.
  'order_edit/word/edit_product': 'product',
  'order_edit/word/order': 'order_details',
  // Its buttons speak of the order; a cart is what the till has.
  'order_edit/word/update_cart': 'pos',
  // A withdrawal and a payout are taken back after a question of the kit, LavkooAskWidget, which has the
  // button that leaves everything as it is.
  'transaction/word/cancel': 'shared',
  'transaction/sheet/ConfirmationDialogWidget': 'shared',
  'seller_center/sheet/ConfirmationDialogWidget': 'shared',
  // The page of the taxes held one line, which led to the report. The menu opens the report itself.
  'menu/page/VatManagementScreen': 'vat_management',
  // The two days a time lies between are asked for by the leaves of a calendar, LavkooLeavesWidget.
  'coupon/word/select_date': 'shared',
  'vat_management/word/start_date': 'shared',
  'vat_management/word/end_date': 'shared',
  'clearance_sale/word/select_date': 'shared',
  'clearance_sale/word/start_date': 'shared',
  'clearance_sale/word/end_date': 'shared',
  'review/word/select_date': 'shared',
  // The report of the taxes held a controller of its scrolling; it hears the end of the list itself now.
  'vat_management/action/dispose': 'shared',
  // The stock of a product and of its choices is written in one sheet, which restock owns.
  'product/action/calculateVariationQuantity': 'restock',
  // The page of a refund kept track of whether it was scrolled to its end and did nothing with it.
  'refund/action/removeListener': 'shared',
  // Under this name a refund showed the date it was asked for. It says so now, and only the page of
  // an order speaks of the date of the order.
  'refund/word/order_date_details': 'order_details',
  // The first page shows what sells best and what is rated highest in rows of its own, and leads to the
  // pages of all of them, which the product feature opens.
  'home/page/MostPopularProductScreen': 'product',
  'home/page/TopSellingProductScreen': 'product',
  // What floats over the foot of the tabs is drawn by the dashboard and not over the whole app any more,
  // so no other page has to hide it.
  'addProduct/action/setVisibility': 'dashboard',
  'shared/action/setVisibility': 'dashboard',
  'shared/action/isShowCookies': 'product',
  // The first page tells where all orders stand on one road and leads to their list, from where a single
  // order is opened.
  'home/page/OrderDetailsScreen': 'order',
  // Who takes an order to the customer, and what is still missing about them, is asked by the part of the
  // orders that stands in the sheet which sets an order up.
  'order_details/word/please_enter_delivery_incentive': 'order',
  'order_details/word/please_enter_delivery_service_name': 'order',
  'order_details/word/please_select_delivery_man': 'order',
  'order_details/word/third_party_delivery_service': 'order',
  // Its fields are filled in at once and not emptied first.
  'order_details/action/clear': 'shared',
  // The head of every sheet closes it, and the one that did something offers to close.
  'order_details/word/close': 'shared',
  'order_details/page/NoDataScreen': 'shared',
  // The first page names the page of the products buyers like best, and hands the name over with the way to it.
  'product/word/most_popular_products': 'home',
  // How many there are of a product and of its choices is written in one rack of bottles, which restock owns.
  'product/action/initVariationController': 'restock',
  'product/action/setCurrentStock': 'restock',
  'product/word/total_quantity': 'restock',
  'product/word/update_quantity': 'restock',
  // The card of a product opened the page that changes it from the page that shows it. Both ask the
  // product's own sheet of deeds now, which also deletes it.
  'product_details/page/AddProductTabView': 'product',
  'shared/action/deleteProduct': 'product',
  'shared/word/are_you_sure_want_to_delete_this_product': 'product',
  'shared/action/apiLanguageCode': 'product',
  // The camera reads a code from the edge of the bill, under the thumb, where a button floated over the
  // whole page of the counter.
  'dashboard/action/scanProductBarCode': 'pos',
};

/// What the calendars of the app said and kept by themselves. One sheet of the kit asks for days and hours now,
/// with its own words for choosing and for leaving. The box that asked for a vacation was opened from nowhere:
/// its days and its note stand on the page of the vacation.
const Set<String> _saidByCalendars = <String>{
  'order/action/selectDate',
  'restock/word/end_date',
  'restock/word/ok',
  'restock/word/start_date',
  'shared/word/ok',
  'shop/sheet/VacationDialogWidget',
  'shop/word/cancel',
  'shop/word/note',
  'shop/word/ok',
  'shop/word/please_select_vacation_date_range',
  'transaction/word/select_date_range',
};

/// The filter of the products keeps what is chosen in it until it is applied, where a dozen lists of the
/// controller were filled and emptied for it; the list of the products asks for its next page by itself.
const Set<String> _keptByTheFilterOfTheProducts = <String>{
  'emptySellerProduct',
  'getAttributeList',
  'getColorList',
  'initFilterData',
  'onChangeAuthorIds',
  'onChangeBrandIds',
  'onChangePublisherIds',
  'onClearAuthorIds',
  'onClearBrandIds',
  'onClearPublisherIds',
  'onToggleAuthorSeeMore',
  'onTogglePublishingHouseSeeMore',
  'removeListener',
  'setFilterIsActive',
  'setFilterSortIndex',
  'setOffset',
  'setSelectedProductType',
  'showBottomLoader',
  'statuss',
  'toggleBrandSeeMore',
  'toggleCategoryChecked',
  'toggleCategorySeeMore',
  'toggleSubCategoryChecked',
  'toggleSubSubCategoryChecked',
  'where',
};

/// A price from and to: two fields and a slider that no page ever showed. The server was never asked for them.
const Set<String> _priceRangeNobodySaw = <String>{
  'initFilterData',
  'max',
  'maxPriceController',
  'min',
  'minPriceController',
  'setPriceRange',
  'setPriceRangeValidity',
};

/// The box in which the quantities of a product were written built the whole form of the product for it, with
/// its colours and attributes. A bottle for each choice stands in their place, with its own name under it.
const Set<String> _saidByTheRackOfBottles = <String>{
  'QuantityUpdateDialogWidget',
  '_stockQuantityController',
  'addColorCode',
  'addVariant',
  'getAttributeList',
  'getColorList',
  'main_stock',
  'product_variations',
  'setAttribute',
  'stock',
};

/// What the till told in messages, headings and questions while the bill was a page behind the goods. The bill
/// shows at the foot of the goods at once what a touch has put on it or taken off, a line that was taken off is
/// brought back where it stood, and the sheet that takes the money shows what the question before a sale asked.
const Set<String> _shownByTheBill = <String>{
  'ConfirmPurchaseDialogWidget',
  'added_cart_successfully',
  'add_to_cart',
  'added_to_cart',
  'bill_summery',
  'cart_product_list',
  'clear',
  'confirm_purchase',
  'customer_information',
  'edit_discount',
  'extra_discount_added_successfully',
  'item',
  'items',
  'phone_no',
  'please_select_at_least_one_product',
  'product_list',
  'quantity_updated',
  'remove_from_cart_successfully',
  'scan_item_or_add_from_item',
  'total_price',
  'update_cart',
};

/// What the till reckoned and remembered in several places at once. A line of the bill knows its own choice and
/// its worth, one sum adds them up, and the sheet of a product keeps what is taken of it. The balance of a wallet
/// is read from the customer on the bill; the field it was copied into could not be seen.
const Set<String> _keptByTheBill = <String>{
  '_customerWalletController',
  'calculateHoldOrderPrice',
  'calculateProductPrice',
  'checkWalletAmount',
  'containsNumberExceptZero',
  'initData',
  'initDigitalVariationIndex',
  'isFilterReset',
  'setCartVariantIndex',
  'setCartVariationIndex',
  'setSelectedCategoryForFilter',
  'setUpdatePaidAmount',
  'updateQuantity',
};

typedef Inventory = Map<String, Map<String, Set<String>>>;

/// What the form of a product said around its fields while it was three long pages: the names of their parts and what each
/// was for, the buttons under them, and the lists something was picked from. It has five chapters now, each with a name
/// and a sentence of its own, a button that says where it leads, and chips and tiles in place of the lists.
const Set<String> _saidAroundTheForm = <String>{
  'NoDataScreen',
  'attribute',
  'basic_info',
  'colour_wise_images',
  'delivery_type',
  'enter_a_variant_name',
  'extension_already_exists',
  'file_upload',
  'filetype_already_exists',
  'general_info',
  'general_setup',
  'go_back',
  'here_you_can_set_up_the_foundational_details',
  'here_you_can_setup_the_price',
  'here_you_can_setup_the_product',
  'maximum_image_size',
  'no_category_found',
  'no_variant_added_yet',
  'price_s',
  'select_attribute',
  'select_file_type',
  'select_unit',
  'seo',
  'statuss',
  'submit',
  'update',
  'variant_already_exist',
  'variation_wise_file_upload',
};

/// What the pages of that form did for its controllers by hand: they emptied and filled them one by one when they opened,
/// checked each page before the next one, turned the tabs and copied what was typed. One draft holds the whole product
/// from the first chapter to the server, and says of every field what is missing in it. The last four are fields that
/// nobody could write in.
const Set<String> _keptByTheDraft = <String>{
  'animateTo',
  'generateVariantTypes',
  'getTitleAndDescriptionList',
  'hasAttribute',
  'initColorCode',
  'initUpload',
  'jumpTo',
  'resetDiscountTypeIndex',
  'resetMetaSeoInfo',
  'setAttribute',
  'setDescription',
  'setNextProductNextScreen',
  'setSelectedPageIndex',
  'setStringImage',
  'setTaxTypeIndex',
  'setTitle',
  'shouldShowUploadFile',
  'validateGeneralInfo',
  'validateVariations',
  '_colorVariationController',
  '_discountController',
  '_taxController',
  '_youtubeLinkController',
};

/// How the assistant was made to write into the form by itself, page after page. It puts what it suggests beside what is
/// there and waits for a yes.
const Set<String> _writtenWithoutAsking = <String>{
  'ai_is_generating_product_details',
  'generateAddProductPageSetup',
  'generateAndSetDataFromImage',
  'generateAndSetOtherData',
  'tap_next_to_automatically_generate',
};

final Map<String, List<RegExp>> _kinds = <String, List<RegExp>>{
  'word': <RegExp>[
    RegExp(r'''getTranslated\(\s*['"]([^'"$]+)['"]'''),
    RegExp(r'''title:\s*['"]([a-z0-9_]+)['"]'''),
  ],
  'page': <RegExp>[
    RegExp(r'\b(?:const\s+)?([A-Z]\w*(?:Screen|Page|TabView))\('),
  ],
  'sheet': <RegExp>[
    RegExp(r'\b([A-Z]\w*(?:Dialog|BottomSheet|Sheet)\w*)\('),
  ],
  'action': <RegExp>[
    RegExp(
        r'\b(?:\w*[cC]ontroller|\w*[pP]rovider|\w*Controller>\([^;{}]{0,60}?\))\s*!?\.\s*([a-z]\w*)\('),
  ],
  'address': <RegExp>[RegExp(r'AppConstants\.(\w*(?:[uU]ri|URI|Url)\w*)')],
  'permission': <RegExp>[
    RegExp(r'SellerPermission\w*\.(\w+)'),
    RegExp(r'PlatformAdmin\w*Permission\w*\.(\w+)'),
  ],
  'field': <RegExp>[
    RegExp(r'\b(_?\w*(?:[cC]ontroller|Ctrl))\s*=\s*TextEditingController\('),
  ],
};

/// Every method a feature reaches for, whatever the variable in front of it is called.
final RegExp _member = RegExp(r'\.([a-z]\w*)\b');

/// Every quoted name. A word that used to be translated where it is written may now be handed over by a
/// list or a function; it is still said as long as the feature names it.
final RegExp _literal = RegExp('''['"]([A-Za-z0-9_-]+)['"]''');

/// What one word said is said by another word of the same feature.
const Map<String, String> _saidOtherwise = <String, String>{
  // A line of the log says in words whether it was answered or refused, and only the refusal keeps its number.
  'platform_admin/word/platform_admin_audit_status':
      'platform_admin_audit_answered',
  'platform_admin/word/platform_admin_device_name_hint':
      'platform_admin_device_name_note',
  // The dots that stood in the empty field of the password are gone; the field carries its name above it.
  'platform_admin/word/password_hint': 'password',
  // The ways of an alert are the boards of a signpost, no longer the options of a plain dialog.
  'platform_admin/sheet/SimpleDialog': 'PlatformSignpostSheet',
  'platform_admin/sheet/SimpleDialogOption': 'PlatformSignpostSheet',
  // The chosen products stand on a tray, and the list of what was not changed is a file, whatever its kind.
  'bulk_jobs/word/clear': 'bulk_put_all_back',
  'brand_claims/word/listings': 'products',
  'brand_claims/word/your_claim': 'brand_your_requests',
  'bulk_jobs/word/download_csv': 'bulk_save_as_file',
  // What is missing in the form of an account is said beside each field, no longer once for all of them.
  'shop/word/check_all_method_field_is_empty': 'fill_this_in',
  'shop/word/do_you_want_to_to_enable_the': 'turn_on_this_account',
  'shop/word/do_you_want_to_to_disable_the': 'turn_off_this_account',
  'shop/word/payment_status': 'offered_when_you_withdraw',
  // The two days of a vacation stand as one range, written by DayNames.
  'shop/word/to': 'you_have_scheduled_shop',
  'shop/word/active': 'offered_when_you_withdraw',
  'shop/word/statuss': 'offered_when_you_withdraw',
  'shop/word/payment_method_list': 'payment_info',
  'shop/word/setup_store_mode': 'go_vacation_mode',
  // The name of the shop was asked for as "first name".
  'shop/word/enter_first_name': 'shop_name_is_required',
  // The two leaves of the days carry their names themselves.
  'shop/word/start_date': 'vacation_duration_type',
  'shop/word/end_date': 'vacation_duration_type',
  // The remark stands under the words of the letter, without a heading of its own.
  'notification/word/note': 'notification_note',
  // Everything that waits, as the figure over the four lamps.
  'action_center/word/all': 'all_levels',
  'action_center/word/dismiss': 'hide_this',
  'action_center/word/hours_late': 'late_by',
  // The day a matter was promised for, in a sentence of its own.
  'control_tower/word/due': 'promised_for',
  'control_tower/word/overdue': 'promised_day_passed',
  'control_tower/word/escalated': 'raised_unanswered',
  'control_tower/word/system_health': 'parts_of_the_shop',
  'control_tower/word/update_status': 'where_it_stands',
  // How often one customer may use a coupon stands among the terms of the whole coupon.
  'coupon/word/limit_for': 'user_limit',
  'coupon/word/user': 'user_limit',
  // The figure is typed as large as it stands on the ticket, and a nought is its hint.
  'coupon/word/discount_amount_hint': 'discount_amount',
  'coupon/word/limit_user_hint': 'limit_for_same_user',
  // Whether an order was paid is the stamp on its receipt.
  'vat_management/word/payment': 'unpaid',
  // The two lines of the page that led to the report, which the menu opens itself now.
  'vat_management/word/reports': 'vat_report',
  'vat_management/word/see_vat_collected_and_applied_on_transactions':
      'total_vat_amount',
  // The button of a question says itself what it does.
  'security/word/confirm': 'remove_person',
  'clearance_sale/word/no': 'cancel',
  'clearance_sale/word/yes': 'take_out_of_the_sale',
  'clearance_sale/word/ok': 'turn_on',
  'menu/word/no': 'stay',
  'menu/word/yes': 'delete_account',
  // Why an account could not be closed is said in the sheet that asks, no longer in a dialog over it.
  'menu/word/warning': 'your_account_was_not_deleted',
  'menu/sheet/DeleteAccountWarningDialogWidget':
      'SignOutConfirmationDialogWidget',
  // The rules of a password stand beside its lock while one types.
  'profile/word/password_be_at_least': 'enter_valid_password',
  // Every failed way in was told as "not verified yet"; each is told for what it is now.
  'auth/word/account_not_verified_yet': 'your_account_is_in_review_process',
  // Each field of the door carries its name above it; the invented people of its hints are gone.
  'auth/word/ENTER_YOUR_EMAIL': 'enter_email_address',
  'auth/word/enter_your_password': 'password',
  'auth/word/email_hint': 'email',
  'auth/word/password_hint': 'password',
  'auth/word/first_name_hint': 'first_name',
  'auth/word/last_name_hint': 'last_name',
  'auth/word/mobile_hint': 'phone',
  'auth/word/number_hint': 'phone',
  'auth/word/store_name_hint': 'shop_name',
  'auth/word/address_hint': 'shop_address',
  'auth/word/seller_information': 'who_opens_the_shop',
  'auth/word/taxpayer_identification_number': 'tax_papers',
  'auth/word/submit': 'send_the_application',
  // The stamped paper says that the request was sent, without a message over it that says the same.
  'auth/word/you_are_successfully_registered': 'shop_register_message1',
  // After the message to the address of e-mail the page itself says where to look, no longer a dialog.
  'auth/word/sent': 'look_into_your_mail',
  'auth/action/animateTo': 'setIndexForTabBar',
  'update/word/update': 'update_to_go_on',
  // While something is on its way the button shows the two rings and says nothing.
  'security/word/saving': 'save',
  // The titles of the pages of the three ways, which are one page now.
  'shipping/word/shipping_method': 'shipping_costs',
  'settings/word/business_settings': 'shipping_costs',
  // The hours of a sale are said of every day: "Every day: 10:00 – 23:30".
  'clearance_sale/word/from': 'every_day',
  'clearance_sale/word/till': 'every_day',
  // The switch of a product was called "status" for those who hear the page; it has its own words now.
  'clearance_sale/word/statuss': 'shown_in_the_sale',
  // Where a rider's money goes is his bank card, under the word his page always had for it.
  'delivery_man/word/bank_info': 'bank_information',
  // The last button of the form says what it does: a new delivery man is added, a known one is saved.
  'delivery_man/word/submit': 'add',
  // His picture stands on his badge; it is asked for in words only where it is missing.
  'delivery_man/word/profile_image': 'profile_image_is_required',
};

bool _isSaidOtherwise(Inventory now, String feature, String kind, String name) {
  final String? other = _saidOtherwise['$feature/$kind/$name'];
  return other != null && isStillThere(now, feature, kind, other);
}

/// The start and the drive of an animation are not something a seller does.
bool isStillThere(Inventory now, String feature, String kind, String name) =>
    _isSaidOtherwise(now, feature, kind, name) ||
    // Which of the three pages was shown, and the fields of all departments, were kept beside the way the shop
    // charges by. The page knows both itself; a way that is offered says so beside its switch.
    (const <String>{'shipping', 'settings'}.contains(feature) &&
        const <String>{
          'iniType',
          'setShippingType',
          'setShippingCost',
          'setShippingTypeIndex',
          'status_updated_successfully',
        }.contains(name) &&
        isStillThere(now, 'settings', 'action', 'setShippingMethodType')) ||
    // Never shown: a card of the shop, a row of two tabs and a floating button that no page opened, the star
    // of a required field, and three fields the page of the shop kept beside those of its settings.
    (feature == 'shop' &&
        const <String>{
          'all_products',
          'product_review',
          'ratting',
          'updateSelectedIndex',
          'removeListener',
          'reverse',
          ' *',
          '*',
          'freeDeliveryOverAmountController',
          'minimumOrderAmountController',
          'subFolderPathCtrl',
        }.contains(name)) ||
    // The search of the held bills was a list of its own that had to look up the place of each; they are
    // narrowed where they stand now, so the place is known.
    (kind == 'action' && name == 'getCartIndexByUserId') ||
    // The square an entry of the menu was drawn as; every entry is checked by its word and its page.
    (kind == 'sheet' && name == 'CustomBottomSheetWidget') ||
    (kind == 'action' && (name == 'forward' || name == 'drive')) ||
    // The dialog that said "sent" is the page itself now, and the countries of the dial codes stand in a sheet of the house instead of
    // the one of their package.
    (feature == 'auth' &&
        kind == 'sheet' &&
        const <String>{'MyDialogWidget', 'SelectionDialog'}.contains(name)) ||
    // The frames a question or a photograph was drawn in, sheets now; the question itself is checked by its words.
    (kind == 'sheet' &&
        const <String>{
          'AlertDialog',
          'ConfirmationDialogWidget',
          'CustomConfirmationDialogWidget',
          'ImageDialogWidget',
        }.contains(name)) ||
    // Whether an order is paid was kept a second time, as a number that nothing read.
    (name == 'setPaymentMethodIndex' &&
        isStillThere(now, feature, kind, 'paymentStatus')) ||
    // The sheet says "set up the order"; where it is asked for and where it opens is one deed.
    (feature == 'order_details' &&
        name == 'order_setup' &&
        isStillThere(now, feature, kind, 'set_up_the_order')) ||
    // An edit stands on the road of what happened to the order with its day under it, which needs no name there.
    (feature == 'order_details' &&
        name == 'date' &&
        isStillThere(now, feature, kind, 'edit_log')) ||
    // The place of an address is known where it is drawn; no controller has to be told of it first.
    (feature == 'order' &&
        name == 'updateInitialPosition' &&
        isStillThere(now, feature, kind, 'updatePosition')) ||
    // The goods to add stand there before a word is typed, so nobody is asked to type one.
    (feature == 'order_edit' &&
        name == 'enter_somethings' &&
        isStillThere(now, feature, kind, 'no_product_found')) ||
    // What the pieces come to is reckoned by the server with the whole order, and stands at the foot of the slip.
    (feature == 'order_edit' &&
        name == 'total_price' &&
        isStillThere(now, feature, kind, 'will_become')) ||
    // Every kind of a product has its own pieces side by side, so no kind has to be chosen before they are counted.
    (feature == 'order_edit' &&
        const <String>{
          'initData',
          'setCartVariantIndex',
          'setCartVariationIndex',
          'setQuantityBottomSheet',
          'updateQuantity',
        }.contains(name) &&
        isStillThere(now, feature, kind, 'quantityOf')) ||
    // Two words of a sheet that no page opened.
    (feature == 'order_edit' &&
        const <String>{'add_to_cart', 'this_shop_is_close_now'}
            .contains(name) &&
        isStillThere(now, feature, kind, 'add_to_order')) ||
    // The number of a parcel may come later, as on the web; the field says so instead of asking for it.
    (feature == 'order_details' &&
        name == 'please_enter_tracking_id' &&
        isStillThere(now, 'order', kind, 'tracking_number_can_wait')) ||
    // The number of the order stands on the button that opens it, and how many pieces come back under the
    // name every page has for it.
    (feature == 'refund' &&
        name == 'order_id_small' &&
        isStillThere(now, feature, kind, 'order')) ||
    (feature == 'refund' &&
        name == 'qty' &&
        isStillThere(now, feature, kind, 'quantity')) ||
    // Whether days were chosen was kept a second time beside the days, and set even when none were.
    (feature == 'refund' &&
        const <String>{'setFilterActive', 'setInitialResetButton'}
            .contains(name) &&
        isStillThere(now, feature, kind, 'getRefundList')) ||
    // The page listened to its own row of tabs, and emptied a field that is gone with its sheet.
    (feature == 'refund' &&
        const <String>{'addListener', 'removeListener', 'clear'}
            .contains(name) &&
        isStillThere(now, feature, kind, 'setIndex')) ||
    // A sheet is left by its cross, by pulling it down or by touching beside it.
    (feature == 'returns' &&
        name == 'cancel' &&
        isStillThere(now, feature, kind, 'reject_return')) ||
    // One card shows the account of the shop and of its riders, with one name for whose it is.
    (feature == 'bank_info' &&
        name == 'ac_holder' &&
        isStillThere(now, feature, kind, 'account_holder')) ||
    // Two tables of the orders of a period, those on their way and those that are over. They stand on one
    // road now, under one heading.
    (feature == 'home' &&
        const <String>{'business_analytics', 'completed_orders'}
            .contains(name) &&
        isStillThere(now, feature, kind, 'where_the_orders_stand')) ||
    (feature == 'product' &&
        _keptByTheFilterOfTheProducts.contains(name) &&
        isStillThere(now, feature, 'action', 'showProducts')) ||
    (const <String>{'product', 'order_details'}.contains(feature) &&
        _priceRangeNobodySaw.contains(name)) ||
    (const <String>{'product', 'restock'}.contains(feature) &&
        _saidByTheRackOfBottles.contains(name) &&
        isStillThere(now, 'restock', 'action', 'initVariationController')) ||
    // The requests are narrowed and read again by one deed, and how many buyers wait is said as that.
    (feature == 'restock' &&
        const <String>{'emptyReStockData', 'total_request'}.contains(name) &&
        isStillThere(now, feature, 'word', 'buyers_who_wait')) ||
    // The name of a sheet's state, which nobody outside of its file has to know.
    (kind == 'sheet' && name == 'RestockSheetWidgetState') ||
    // Whether the platform lets a product into the shop is said in the shop's own words, and a page that
    // has the parts "product", "reviews" and "stock" needs no second name for the list of its reviews.
    (const <String>{'product', 'product_details'}.contains(feature) &&
        name == 'new_request' &&
        isStillThere(now, 'product_details', kind, 'waits_for_the_platform')) ||
    (feature == 'product_details' &&
        name == 'denied' &&
        isStillThere(now, feature, kind, 'refused_by_the_platform')) ||
    (feature == 'product_details' &&
        name == 'review_list' &&
        isStillThere(now, feature, kind, 'reviews')) ||
    // The parts of that page are chosen by a touch it hears itself, and its description opens by itself.
    (feature == 'product_details' &&
        const <String>{
          'addListener',
          'removeListener',
          'updateVisibleProductDescription',
        }.contains(name) &&
        isStillThere(now, feature, 'word', 'see_more')) ||
    // The label shows the product itself, so its name needs no heading; how many are printed is a number of labels.
    (feature == 'barcode' &&
        const <String>{'product_name', 'qty'}.contains(name) &&
        isStillThere(now, feature, kind, 'labels_count')) ||
    // The steps of setting a shop up were a box over the page, with what hid the way to them under sheets
    // and other pages. They are a sheet of the kit, and the way to them is a card of the first page.
    (const <String>{
          'CustomTutorialDialog',
          'TutorialDialogController',
          'ShowBottomSheetController',
          'openBottomSheet',
          'closeBottomSheet',
        }.contains(name) &&
        (now['dashboard']?['sheet']?.contains('SetupStepsSheetWidget') ??
            false)) ||
    (_saidByCalendars.contains('$feature/$kind/$name') &&
        (now['shared']?['literal']?.contains('which_days') ?? false)) ||
    // That a shop has no way to be paid yet was said in three pieces, the last of them the word "page". It is
    // one sentence with a button now. The search of the withdrawals was declared and never drawn.
    (feature == 'shared' && kind == 'word' && name == 'page') ||
    (feature == 'transaction' &&
        kind == 'field' &&
        name == 'searchController') ||
    // What is wrong with the amount of a withdrawal stands beside the amount, and names the least one.
    (feature == 'shared' &&
        const <String>{
          'please_enter_amount',
          'withdraw_amount_should_be_grater_then'
        }.contains(name) &&
        isStillThere(now, feature, kind, 'enter_balance') &&
        isStillThere(now, feature, kind, 'minimum_amount')) ||
    // The page of the taxes held one line, which led to the report; the menu opens the report itself. The
    // page of the expenses was a frame with the words "need design" that nothing opened.
    (feature == 'vat_management' &&
        const <String>{'VatManagementScreen', 'ExpenseReportScreen'}
            .contains(name) &&
        (now['menu']?['page']?.contains('VatReportScreen') ?? false)) ||
    // Why a product cannot be in the sale was a cloud that opened over a mark; it is written beneath the
    // product now. The search for a product is the one of the list that suggests them.
    (feature == 'clearance_sale' &&
        const <String>{'showTooltip', 'searchController'}.contains(name) &&
        isStillThere(now, feature, 'word', 'your_products_unit')) ||
    // The page that only showed a review was opened from nowhere. A review is read on the page it is
    // answered on, which fills in the answer by itself; its pictures open in the kit's dark room.
    (feature == 'review' &&
        const <String>{
          'ReviewFullViewScreen',
          'review_details',
          'emptyReplyText',
          'ImageDialogWidget',
        }.contains(name) &&
        isStillThere(now, feature, 'page', 'ReviewReplyScreen')) ||
    // The day and hour of a touched message are written by the one writer of days. The dark room goes to
    // any picture of its strip, and with the buttons at the ends of the strip to the one beside it.
    (feature == 'chat' &&
        const <String>{'getOnPressChatTime', 'nextPage', 'previousPage'}
            .contains(name) &&
        isStillThere(now, feature, kind, 'animateToPage')) ||
    // The heads of a table's columns: the ways of delivery are cards that name what is on them, and a line of a
    // receipt needs neither a number nor a name for its product.
    (feature == 'settings' &&
        kind == 'word' &&
        const <String>{'sl', 'action', 'details'}.contains(name)) ||
    (feature == 'pos' &&
        const <String>{'sl', 'product_info', 'select'}.contains(name) &&
        isStillThere(now, feature, 'word', 'paper_width')) ||
    // The button shows that it prints and then says what came of it; what to do where no printer is found is one sentence.
    (feature == 'pos' &&
        const <String>{
          'printing',
          'please_enable_your_location_and_bluetooth_in_your_system',
        }.contains(name) &&
        isStillThere(now, feature, kind, 'no_printer_is_paired')) ||
    // The receipt adds up the prices the server recorded with the sale instead of working them out of the product again.
    (feature == 'pos' &&
        const <String>{
          'calculateInvoiceProductPrice',
          'calculateInvoiceProductDiscount',
        }.contains(name) &&
        isStillThere(now, feature, kind, 'getInvoiceData')) ||
    (feature == 'pos' &&
        _shownByTheBill.contains(name) &&
        isStillThere(now, feature, 'word', 'taken_off_the_bill') &&
        isStillThere(now, feature, 'word', 'take_the_payment')) ||
    (feature == 'pos' &&
        _keptByTheBill.contains(name) &&
        isStillThere(now, feature, 'action', 'askForTheTaxSoon')) ||
    // The sales that wait have one name, on the page of the counter and over their own list.
    (feature == 'pos' &&
        const <String>{'hold_orders', 'your_hold_orders'}.contains(name) &&
        isStillThere(now, feature, kind, 'held_sales')) ||
    // The shades of a product are a row of their colours in the sheet that all choices of a product share, and
    // the card of a file that is downloaded says so instead of naming the kind of every product.
    (feature == 'pos' &&
        const <String>{'color', 'product_type'}.contains(name) &&
        isStillThere(now, feature, 'literal', 'digital')) ||
    // The departments are chosen without an order to choose one first: none chosen is all of them.
    (feature == 'pos' &&
        name == 'please_select_a_category_to_filter' &&
        isStillThere(now, feature, kind, 'goods_of_all_categories')) ||
    // The book of the customers is found by its own words, and a mistake is named beside its field.
    (feature == 'pos' &&
        const <String>{'search', 'search_customer'}.contains(name) &&
        isStillThere(now, feature, kind, 'name_or_whole_number')) ||
    (feature == 'pos' &&
        name == 'email_name_is_required' &&
        isStillThere(now, feature, kind, 'email_is_required')) ||
    // A coupon that left no room for the discount says so on its own sheet, where it was put on the bill.
    (feature == 'pos' &&
        name == 'extra_discount_exceeds' &&
        isStillThere(now, feature, kind, 'coupon_took_the_discount_back')) ||
    (const <String>{'addProduct', 'shared'}.contains(feature) &&
        _saidAroundTheForm.contains(name) &&
        isStillThere(now, 'addProduct', 'word', 'chapter_basics_note') &&
        isStillThere(now, 'addProduct', 'word', 'it_is_there_already')) ||
    (const <String>{'addProduct', 'shared'}.contains(feature) &&
        _keptByTheDraft.contains(name) &&
        isStillThere(now, 'addProduct', 'action', 'whatIsMissing')) ||
    (const <String>{'addProduct', 'ai'}.contains(feature) &&
        _writtenWithoutAsking.contains(name) &&
        isStillThere(now, 'ai', 'word', 'take_it_over')) ||
    // Praise and encouragement around the question which product it is.
    (feature == 'ai' &&
        const <String>{'great', 'feel_free_to_describe_it_your_own_way'}
            .contains(name) &&
        isStillThere(now, feature, kind,
            'now_tell_me_which_product_you_want_to_create_just_type_it_simply_like')) ||
    // The labels are shown, not generated.
    (feature == 'barcode' &&
        name == 'generate' &&
        isStillThere(now, feature, kind, 'labels_count')) ||
    // The question before a sale is thrown away is answered by what it does, not by yes and no.
    (feature == 'pos' &&
        const <String>{'yes', 'no'}.contains(name) &&
        isStillThere(now, feature, kind, 'remove_sale_confirmation')) ||
    (now[feature]?[kind]?.contains(name) ?? false) ||
    (kind == 'word' && (now[feature]?['literal']?.contains(name) ?? false)) ||
    (kind == 'action' && (now[feature]?['member']?.contains(name) ?? false));

final RegExp _comment = RegExp(r'(?<!:)//.*$|/\*[\s\S]*?\*/', multiLine: true);

Inventory readTheApp({String root = 'lib'}) {
  final Inventory found = <String, Map<String, Set<String>>>{};
  for (final FileSystemEntity entity
      in Directory(root).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final List<String> path = entity.uri.pathSegments;
    final int at = path.lastIndexOf('features');
    final String feature = at < 0 ? 'shared' : path[at + 1];
    final String source = entity.readAsStringSync().replaceAll(_comment, '');
    <String, List<RegExp>>{
      ..._kinds,
      'literal': <RegExp>[_literal],
      'member': <RegExp>[_member],
    }.forEach((String kind, List<RegExp> patterns) {
      for (final RegExp pattern in patterns) {
        for (final RegExpMatch match in pattern.allMatches(source)) {
          found
              .putIfAbsent(feature, () => <String, Set<String>>{})
              .putIfAbsent(kind, () => <String>{})
              .add(match[1]!);
        }
      }
    });
  }
  return found;
}

Map<String, Object> toJson(Inventory inventory) => <String, Object>{
      for (final String feature in inventory.keys.toList()..sort())
        feature: <String, Object>{
          for (final String kind in _kinds.keys)
            if (inventory[feature]![kind] != null)
              kind: inventory[feature]![kind]!.toList()..sort(),
        },
    };

void main(List<String> arguments) {
  final Inventory now = readTheApp();
  if (!arguments.contains('--matrix')) {
    stdout.writeln(const JsonEncoder.withIndent(' ').convert(toJson(now)));
    return;
  }

  final Map<String, dynamic> before =
      jsonDecode(File('test/feature_baseline.json').readAsStringSync())
          as Map<String, dynamic>;
  final StringBuffer page = StringBuffer('''
# Every function of the seller app, before and after the redesign

Written by `dart run tool/feature_inventory.dart --matrix` from the source. "Before" is
`test/feature_baseline.json`, taken at the baseline commit; `test/no_feature_is_lost_test.dart` fails
when anything of it is no longer reached, and names it.

| Feature | Pages | Dialogs and sheets | Actions | Fields | Server addresses | Permissions | Words | Lost |
|---|---:|---:|---:|---:|---:|---:|---:|---|
''');
  before.forEach((String feature, dynamic kinds) {
    int count(String kind) =>
        ((kinds as Map<String, dynamic>)[kind] as List<dynamic>?)?.length ?? 0;
    final List<String> lost = <String>[
      for (final MapEntry<String, dynamic> kind
          in (kinds as Map<String, dynamic>).entries)
        for (final dynamic name in kind.value as List<dynamic>)
          if (!isStillThere(
              now,
              movedTo['$feature/${kind.key}/$name'] ?? feature,
              kind.key,
              name as String))
            name,
    ];
    page.writeln(
        '| $feature | ${count('page')} | ${count('sheet')} | ${count('action')} | '
        '${count('field')} | ${count('address')} | ${count('permission')} | ${count('word')} | '
        '${lost.isEmpty ? 'none' : lost.join(', ')} |');
  });
  page.writeln('\n## By name\n');
  before.forEach((String feature, dynamic kinds) {
    page.writeln('### $feature\n');
    (kinds as Map<String, dynamic>).forEach((String kind, dynamic names) {
      page.writeln('* $kind: ${(names as List<dynamic>).join(', ')}');
    });
    page.writeln();
  });
  Directory('docs').createSync();
  File('docs/FEATURE_PRESERVATION.md').writeAsStringSync(page.toString());
}
