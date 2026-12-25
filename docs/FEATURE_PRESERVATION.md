# Every function of the seller app, before and after the redesign

Written by `dart run tool/feature_inventory.dart --matrix` from the source. "Before" is
`test/feature_baseline.json`, taken at the baseline commit; `test/no_feature_is_lost_test.dart` fails
when anything of it is no longer reached, and names it.

| Feature | Pages | Dialogs and sheets | Actions | Fields | Server addresses | Permissions | Words | Lost |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| action_center | 4 | 1 | 1 | 0 | 1 | 0 | 15 | none |
| addProduct | 6 | 1 | 103 | 14 | 6 | 0 | 126 | none |
| ai | 0 | 3 | 17 | 1 | 0 | 0 | 26 | none |
| auth | 7 | 2 | 32 | 14 | 8 | 1 | 98 | none |
| automation | 2 | 1 | 2 | 0 | 1 | 0 | 30 | none |
| bank_info | 2 | 0 | 4 | 4 | 2 | 0 | 20 | none |
| barcode | 1 | 0 | 2 | 1 | 1 | 0 | 10 | none |
| brand_claims | 1 | 0 | 1 | 0 | 1 | 0 | 13 | none |
| bulk_jobs | 4 | 0 | 5 | 2 | 3 | 0 | 21 | none |
| chat | 5 | 1 | 29 | 2 | 6 | 0 | 15 | none |
| clearance_sale | 2 | 2 | 26 | 3 | 2 | 0 | 59 | none |
| control_tower | 1 | 0 | 1 | 0 | 3 | 0 | 12 | none |
| coupon | 4 | 1 | 6 | 7 | 0 | 0 | 47 | none |
| dashboard | 9 | 2 | 11 | 0 | 0 | 1 | 5 | none |
| delivery_man | 13 | 2 | 27 | 14 | 3 | 0 | 95 | none |
| emergency_contract | 2 | 0 | 7 | 3 | 0 | 0 | 12 | none |
| finance_control | 1 | 0 | 1 | 0 | 1 | 0 | 19 | none |
| home | 5 | 1 | 31 | 0 | 0 | 0 | 15 | none |
| inventory | 2 | 1 | 1 | 2 | 5 | 0 | 17 | none |
| language | 1 | 0 | 1 | 0 | 0 | 0 | 2 | none |
| maintenance | 3 | 0 | 4 | 0 | 0 | 0 | 3 | none |
| menu | 32 | 3 | 3 | 0 | 0 | 1 | 53 | none |
| more | 1 | 0 | 0 | 0 | 0 | 0 | 0 | none |
| notification | 2 | 1 | 2 | 0 | 1 | 0 | 5 | none |
| order | 4 | 2 | 14 | 7 | 4 | 0 | 33 | none |
| order_details | 6 | 5 | 23 | 3 | 1 | 0 | 130 | none |
| order_edit | 1 | 2 | 16 | 1 | 0 | 0 | 22 | none |
| platform_admin | 34 | 5 | 55 | 0 | 1 | 0 | 419 | none |
| pos | 9 | 12 | 56 | 7 | 4 | 0 | 141 | none |
| product | 11 | 5 | 49 | 4 | 5 | 0 | 49 | none |
| product_details | 3 | 0 | 16 | 1 | 0 | 0 | 47 | none |
| profile | 5 | 1 | 8 | 5 | 2 | 0 | 24 | none |
| refund | 4 | 3 | 13 | 1 | 1 | 0 | 43 | none |
| reports | 4 | 0 | 3 | 0 | 7 | 0 | 24 | none |
| restock | 2 | 5 | 20 | 3 | 1 | 0 | 22 | none |
| returns | 3 | 1 | 2 | 0 | 1 | 0 | 19 | none |
| review | 5 | 2 | 16 | 2 | 1 | 0 | 22 | none |
| security | 2 | 1 | 1 | 0 | 3 | 15 | 62 | none |
| seller_center | 5 | 3 | 8 | 2 | 7 | 0 | 69 | none |
| settings | 5 | 2 | 13 | 3 | 0 | 0 | 24 | none |
| shared | 16 | 11 | 26 | 1 | 2 | 0 | 49 | none |
| shipping | 4 | 0 | 7 | 0 | 8 | 0 | 9 | none |
| shop | 10 | 3 | 44 | 13 | 2 | 0 | 126 | none |
| splash | 6 | 0 | 4 | 0 | 2 | 0 | 3 | none |
| statement | 3 | 0 | 1 | 0 | 2 | 0 | 11 | none |
| storefront | 0 | 1 | 2 | 0 | 3 | 0 | 7 | none |
| transaction | 2 | 3 | 6 | 1 | 1 | 0 | 20 | none |
| update | 1 | 0 | 0 | 0 | 0 | 0 | 4 | none |
| vat_management | 4 | 2 | 6 | 0 | 0 | 0 | 27 | none |
| wallet | 4 | 1 | 8 | 0 | 0 | 0 | 13 | none |

## By name

### action_center

* word: action_center, all, close, dismiss, fix_listing, hours_late, hours_left, insight_product_rejected, listing_score, more_waiting, no_rejection_reason_recorded, nothing_needs_attention, product_not_found, stock, view_all
* page: ActionCenterScreen, AddProductTabView, NoDataScreen, OrderDetailsScreen
* sheet: AlertDialog
* action: getInsights
* address: actionCenterUri

### addProduct

* word: add_at_least_one_variant_for_every_attribute, add_meta_titles_descriptions_and_images_for_products, add_product, add_the_youtube_video_link_here, additional_product_images, ai_is_generating_product_details, author_creator_artist, basic_info, click_to_add, color, colour_wise_images, current_stock, delivery_type, determine_the_maximum_size_or, digital_product_deleted_successfully, digital_product_file_empty, digital_product_price_empty, digital_product_sku_empty, digital_product_variation_empty, discount_amount, enable_and_manage_different_variations, enter_minimum_order_quantity, enter_price_for_every_variant, enter_quantity_for_every_variant, enter_shipping_cost, enter_total_quantity, enter_unit_price, extension, extension_already_exists, file, file_type_jpg_jpeg, file_upload, filetype_already_exists, general_info, general_setup, generate_code, generating, go_back, here_you_can_set_up_the_foundational_details, here_you_can_setup_the_price, here_you_can_setup_the_product, here_you_can_setup_the_product_attribute, here_you_setup_color_wise_variations, image_upload_failed, index, input_max_video_preview_value, input_snippet_value, invalid_file_type, jpg_png_less_then_1_mb, max_image_preview, max_snippet, max_video_preview, maximum_characters_for, maximum_image_size, maximum_seconds_for_the_video, meta_description_hint, meta_image, meta_title, minimum_order_quantity, next, no_archive, no_brand, no_category_found, no_follow, no_image_index, no_index, no_snippet, other_attributes, please_add_color_image, please_add_your_product_tax, please_choose_digital_product, please_input_all_des, please_input_all_title, price_s, pricing_and_others, product_add_failed, product_added_successfully, product_code_is_required, product_code_minimum_6_digit, product_code_sku, product_description, product_description_required, product_name, product_name_required, product_seo, product_seo_settings, product_type, product_updated_successfully, product_video_link, provide_embedded_link, publishing_house, quantity_updated_successfully, ratio_1_1, select_a_category, select_a_unit, select_at_least_one_file_type_to_work, select_brand, select_category, select_file_type, select_tax_rate, select_unit, seo, setup_how_to_indexing_snippet_preview, shipping_cost, shipping_cost_multiply, sku, statuss, sub_category, sub_sub_category, submit, tags, tap_next_to_automatically_generate, type_color_name, unit_price, update, update_product, upload_any_additional_images_for, upload_file, upload_preview_file, upload_product_color_image, upload_product_image, upload_thumbnail, upload_thumbnail_image, variation_wise_file_upload, variations, youtube_video_link
* page: AddProductNextScreen, AddProductScreen, AddProductSeoScreen, AddProductTabView, NoDataScreen, ProductListMenuScreen
* sheet: AiGeneratorBottomSheet
* action: addAuthor, addColorCode, addDigitalProductVariation, addExtension, addListener, addProduct, addProductImage, addPublishingHouse, addToSelectedTaxList, addVariant, addWithColorImage, animateTo, apiLanguageCode, deleteDigitalPreviewFile, deleteDigitalVariationFile, deleteProductImage, dispose, emptyDigitalProductData, emptyWithColorImage, generateAndSetOtherData, generateGeneralSetup, generateLimitCheck, generateMetaSeoSetup, generatePricing, generateTitle, generateVariantTypes, generateVariationSetup, getAttributeList, getBrandList, getCategoryList, getColorList, getDigitalVariationModel, getEditProduct, getProductImage, getRestockProductList, getStockOutProductList, getSubCategoryList, getSubSubCategoryList, getTaxVatList, getTitleAndDescriptionList, getUserToken, initColorCode, initDigitalProductVariation, initUpload, isSelected, jumpTo, onClearColorVariations, onDeleteColorImages, onUploadColorImages, pickFileDigitalProductPreview, pickFileForDigitalProduct, pickImage, processVariantData, removeAuthor, removeCategory, removeColorCode, removeDigitalVariant, removeExtension, removeFileForDigitalProduct, removeImage, removeProductImage, removePublishingHouse, removeToSelectedTaxList, removeVariant, removeWithColorImage, resetCategory, resetDiscountTypeIndex, resetMetaSeoInfo, setAiBrandIndex, setAiCategoryIndex, setAttribute, setAuthorPublishingData, setBrandIndex, setCategoryIndex, setCurrentStock, setDescription, setDigitalProductTypeIndex, setDiscountTypeIndex, setImagePreviewType, setIsAttributeActive, setNextProductNextScreen, setPreviewData, setProductTypeIndex, setProductVatTax, setRequestType, setSelectedFileName, setSelectedPageIndex, setStringImage, setSubCategoryIndex, setSubSubCategoryIndex, setTaxTypeIndex, setTitle, setValueForUnit, setVisibility, shouldShowUploadFile, toggleAttribute, toggleMultiply, updateSetupGuideApp, updateState, updateTutorialFlow, uploadDigitalProduct, validateGeneralInfo, validateVariations
* address: addProductUri, attributeUri, categoryUri, editProductUri, updateProductUri, uploadProductImageUri
* field: _colorVariationController, _discountController, _seoDescriptionController, _seoTitleController, _taxController, _totalQuantityController, _youtubeLinkController, discountController, maxImagePreviewController, maxSnippetController, minimumOrderQuantityController, shippingCostController, unitPriceController, youtubeLinkController

### ai

* word: add, ai_assistance_description, ai_may_make_mistakes, analyze_and_generate_content, enter_sample_keyword, enter_some_keywords_you_want_in_the_name, feel_free_to_describe_it_your_own_way, generate_food_name, generate_product_name, generates_left, generating, great, hi_there, i_am_here_to_help_you, keyword, now_tell_me_which_product_you_want_to_create_just_type_it_simply_like, or_you_can_give_related_title_we_will_generate_some_new_title_for_you, please_add_a_keyword_to_generate_food_name, please_give_proper_image_to_generate_full_data_for_your_food, please_upload_an_image, suggested_food_name, tap_next_to_automatically_generate, try_to_use_a_clean_and_avoid_blur_image, upload_image, use, use_as_close_as_your_product_image
* sheet: AiGeneratorBottomSheet, GenerateTitleBottomSheet, ImageAnalyzeBottomSheet
* action: addAiAttribute, addAiColorVariation, generateAddProductPageSetup, generateAndSetDataFromImage, generateAndSetOtherData, generateTitleSuggestions, initializeKeyWords, pickImage, removeImage, removeKeyWord, setAIProductVatTax, setDiscountTypeIndex, setKeyWord, setRequestType, setTitle, toggleMultiply, updateMetaSeoInfo
* field: _titleController

### auth

* word: 1_lower_case, 1_number, 1_special_character, 1_upper_case, 8_or_more_character, EMAIL_MUST_BE_REQUIRED, ENTER_YOUR_EMAIL, PHONE_MUST_BE_REQUIRED, account_not_verified_yet, address_hint, been_sent, confirm_password, confirm_password_is_required, dont_have_an_account, email, email_hint, email_is_ot_valid, email_is_required, enter_email_address, enter_email_for_password_reset, enter_password, enter_phone_number_for_password_reset, enter_tin_number, enter_valid_email, enter_valid_password, enter_your_password, expire_date, first_name, first_name_hint, first_name_is_required, forget_password, i_agree_to_your, i_didnt_receive_the_code, input_valid_otp, input_valid_phone_number, invalid_credential, last_name, last_name_hint, last_name_is_required, login, manage_your_business_from_app, mobile_hint, new_password, number_hint, ok, password_did_not_match, password_hint, password_is_mismatch, password_is_required, password_minimum_length_is_6, password_reset, password_reset_successfully, password_should_be, phone, phone_is_required, phone_number_is_not_valid, please_enter_4_digit_code, please_submit_a_valid_phone_number, proceed_to_next, profile_image_is_required, recovery_link_sent, registration_here, remember_me, resend_code, resend_code_successful, reset_password, secondary_banner, secondary_banner_is_required, select_date, seller_information, send_email, send_otp, sent, shop_address, shop_address_is_required, shop_banner_is_required, shop_logo_is_required, shop_name, shop_name_is_required, shop_register_message1, shop_register_message2, single_file_size_can_not_be_more_than, something_went_wrong, store_banner, store_image, store_logo, store_name_hint, submit, successfully, taxpayer_identification_number, terms_and_condition, tin_certificate, tin_file_size, to_admin, upload_file, verify, you_are_successfully_registered, your_account_is_in_review_process
* page: AuthScreen, DashboardScreen, ForgotPasswordScreen, HtmlViewScreen, LoginScreen, RegistrationScreen, VerificationScreen
* sheet: MyDialogWidget, SelectionDialog
* action: animateTo, apply, clear, clearShopModel, clearUserEmailAndPassword, dispose, dropPosCart, emptyRegistrationData, firebaseOtpVerification, forgetSignedInSeller, forgotPassword, getCurrentLanguage, getUserEmail, getUserPassword, isPasswordValid, login, pickImage, pickTinCertificateFile, pickTinExpireDate, primeCredentialCache, registration, removeTinCertificateFile, resetPassword, saveUserNumberAndPassword, setCountryDialCode, setIndexForTabBar, setUnAuthorize, showHidePass, then, toggleRememberMe, validPassCheck, verifyOtp
* address: baseUrl, forgotPasswordUri, loginUri, logoutUri, resetPasswordUri, setCurrentLanguageUri, tokenUri, verifyOtpUri
* permission: unrestricted
* field: _confirmPasswordController, _controller, _emailController, _numberController, _passwordController, confirmPasswordController, emailController, firstNameController, lastNameController, passwordController, phoneController, shopAddressController, shopNameController, tinNumberController

### automation

* word: at_least, at_most, automation, between, cancel, changes_made, comma_separated_ids, delete, delete_rule, delete_rule_keeps_its_history, last_run, limits, limits_explained, nothing_matches_this_rule_right_now, only_the_marketplace_can_start_this_rule_again, pause, preview, preview_changes_nothing, rule_has_never_changed_anything, rules, run_now, save, scope, scope_explained, this_would_stop_instead_of_running, times_run, undo, undone, what_automation_did, would_match
* page: AutomationRuleFormScreen, AutomationScreen
* sheet: AlertDialog
* action: dispose, load
* address: automationUri

### bank_info

* word: ac_holder, account_no, account_no_hint, bank, bank_info, bank_info_updated_successfully, bank_name, bank_name_hint, branch, branch_name, branch_name_hint, change_something, edit_info, enter_account_no, enter_bank_name, enter_branch_name, enter_holder_name, holder_name, save, you_should_fill_up
* page: BankEditingScreen, BankInfoScreen
* action: dispose, getUserToken, setWarningValue, updateBankInfo
* address: baseUrl, sellerUri
* field: _accountController, _bankNameController, _branchController, _holderNameController

### barcode

* word: bar_code_generator, barcode_downloaded_successfully, code, download, generate, maximum_quantity_270, please_enter_from_1_to_270, product_name, qty, reset
* page: BarCodeGenerateScreen
* action: barCodeDownload, setBarCodeQuantity
* address: barCodeGenerateUri
* field: quantityController

### brand_claims

* word: a_claim_needs_at_least_one_document, a_person_reviews_this_claim, brands, documents_attached, evidence, explain_the_relationship, listings, save, send_for_review, take_it_back, you_are_the, you_do_not_sell_under_any_brand, your_claim
* page: BrandClaimsScreen
* action: load
* address: brandClaimsUri

### bulk_jobs

* word: apply, bulk_change_price, bulk_change_stock, bulk_changed, bulk_choose_products, bulk_new_change, bulk_not_changed, bulk_operations, bulk_products_not_changed, bulk_products_will_change, bulk_result, bulk_select_loaded, bulk_selected, bulk_still_running, clear, download_csv, download_failed, saved_to, search_by_product_name, stock, value
* page: BulkEditScreen, BulkJobReceiptScreen, BulkJobsScreen, NoDataScreen
* action: addListener, apiLanguageCode, dispose, getBulkJob, getBulkJobs
* address: bulkJobsUri, bulkPriceUpdateUri, bulkStockUpdateUri
* field: _searchController, _valueController

### chat

* word: can_not_select_more_than, customer, delivery-man, from_gallery, inbox, invalid_file_type, maximum_file_size, maximum_image_size, open_camera, search, sending, sent_attachment, single_file_size_can_not_be_more_than, total_images_size_can_not_be_more_than, type_here
* page: ChatScreen, DashboardScreen, InboxScreen, MediaViewerScreen, NoDataScreen
* sheet: CustomImagePickBottomSheet
* action: addListener, clear, clearOpenConversation, downloadFile, file, generateThumbnail, getChatList, getChatTime, getChatTimeWithPrevious, getMessageList, getOnPressChatTime, getUserToken, getXFileFromMediaFileModel, isSameUserWithNextMessage, isSameUserWithPreviousMessage, isVideoExtension, networkUrl, nextPage, pickMultipleMedia, pickOtherFile, previousPage, seenMessage, sendMessage, setEmojiPickerValue, setOpenConversation, setUserTypeIndex, toggleOnClickMessage, toggleSendButtonActivity, updateMessageSeen
* address: baseUrl, cartUri, chatSearchUri, messageUri, seenMessageUri, sendMessageUri
* field: _controller, _textEditingController

### clearance_sale

* word: active_clearance_sale_offer, add_product_show_in_the_clearance, add_products, always_active, are_you_sure_remove_all_item, are_you_sure_remove_this_item, brand, cancel, category, clear_all, clearance_sale, clearance_sale_confirmation, clearance_sale_customer_message, close_time, delete_product, discount, discount_amount, discount_amount_cannot_grater_then_product_price, discount_amount_is, discount_cannot_grater_then, discount_type, edit_discount, end_date, end_date_is_required, end_date_should_not_before_start_date, end_time_cannot_be, enter_somethings, flat_discount, from, no, offer_active_time, ok, once_you_remove_all_item, once_you_remove_the_item, open_time, pick_time, please_setup_the_configuration_first, product_added_successfully, product_discount_updated, product_list, product_wise_discount, reset, save, search_products, select_date, select_start_and_end_time, setup_offer_logic, setup_updated_successfully, show_your_offer_in_the_store_details, some_product_contains_wrong_amount, specific_time_in_a_day, start_date, start_date_is_required, statuss, stock, till, update, yes, your_products_unit
* page: ClearanceSaleScreen, ClearanceSearchProductScreen
* sheet: DeleteConfirmationDialogWidget, ShowConfirmationBottomSheetWidget
* action: apiLanguageCode, clear, clearSelectedProducts, clearanceSaleProductAdd, clearanceSaleProductUpdate, deleteClearanceSaleAllProduct, deleteClearanceSaleProductList, emptySearchListAddList, getClearanceConfigData, getClearanceSaleProductList, getMinMaxValues, getSearchProductList, getVariationMinimumPrice, isEndDateValid, isEndTimeValid, removeSelectedProduct, resetConfig, saveClearanceConfigData, selectDate, setSelectedDiscountType, setSelectedOfferActiveType, setSelectedProduct, setSelectedProductDiscountType, showTooltip, updateClearanceSaleProductStatus, updateConfigStatus
* address: cartUri, sellerProductUri
* field: discountController, searchController, skuController

### control_tower

* word: affected, control_tower, due, escalated, more_waiting, nothing_needs_attention, orders, overdue, revenue, system_health, today, update_status
* page: ControlTowerScreen
* action: load
* address: controlTowerIssueUri, controlTowerUri, dailyBriefingUri

### coupon

* word: all_customer, amount_is_required, coupon_added_successfully, coupon_code, coupon_code_copied, coupon_code_is_required, coupon_deleted_successfully, coupon_list, coupon_setup, coupon_status_update_successfully, coupon_title, coupon_title_hint, coupon_title_is_required, coupon_tooltip, coupon_type, coupon_updated_successfully, coupons_of_the_platform, delete, discount_amount, discount_amount_hint, discount_amount_should_be_less_then, discount_on_purchase, discount_type, edit, end_date_is_required, expire_date, free_delivery, generate_code, limit_for, limit_for_same_user, limit_is_required, limit_user_hint, max_discount_is_required, maximum_discount, minimum_purchase, minimum_purchase_amount_should_be_greater_than_the_discount_amount, minimum_purchase_hint, minimum_purchase_is_required, off, select_customer, select_date, start_date, start_date_is_required, statuss, submit, update, user
* page: AddNewCouponScreen, CouponListScreen, CustomerSearchScreen, NoDataScreen
* sheet: CouponDetailsDialogWidget
* action: addListener, clearCouponData, getCouponCustomerList, getCouponList, setCustomerInfo, updateCouponStatus
* field: _searchCustomerController, couponCodeController, couponTitleController, discountAmountController, limitController, maximumDiscountController, minimumPurchaseController

### dashboard

* word: do_you_want_to_exit_the_app, exit_app, lets_start, setup_and_start_managing, setup_start_your_selling
* page: AddProductTabView, DashboardScreen, HomePageScreen, MoreScreen, OrderScreen, POSProductScreen, ProductListMenuScreen, ShopScreen, WalletScreen
* sheet: ConfirmationDialogWidget, CustomTutorialDialog
* action: apiLanguageCode, generateLimitCheck, getCartData, getCategoryList, getDigitalAuthor, getPaymentInfoList, getPublishingHouse, getShopInfo, scanProductBarCode, updateSetupGuideApp, updateTutorialFlow
* permission: unrestricted

### delivery_man

* word: accepted, account_holder, account_info, account_number, add_new_delivery_man, address, all, already_withdrawn, amount_collected_from_deliveryman, amount_is_required, approve, approve_this_withdraw_request, approved, available_balance, back, bank_info, bank_information, bank_name, branch_name, cash_in_hand, collect_cash, collected_cash, confirm_password, confirm_password_is_required, current_balance, customer_not_available, delete, delivery_man_added_successfully, delivery_man_details, delivery_man_info, delivery_man_list, delivery_man_setup, delivery_man_updated_successfully, delivery_withdraws, denied, deny, deny_this_withdraw_request, details_information, digital_payment, earning_statement, earnings, edit, email_address, email_is_ot_valid, email_is_required, emergency_contact_list, enter_phone_number, enter_valid_password, first_name, first_name_is_required, history_of_order_no, identity_image, identity_image_is_required, identity_number, identity_number_is_required, last_name, last_name_is_required, next, no_data_found, no_deliveryman_found, no_order_found, note, offline, online, order_deliver, order_history, order_id, order_no, orders, overview, password, password_is_mismatch, password_is_required, password_minimum_length_is_6, pending, pending_withdraw, phone_is_required, phone_number_is_not_valid, profile_image, profile_image_is_required, rating, receive_amount_cantbe_more_then_cash_in_hand, reviews, search, select_identity_type, status_updated_successfully, submit, top_delivery_man, top_delivery_man_list, total_earning, total_withdrawn, withdraw_details, withdraw_list, withdrawable_balance, xid
* page: AddNewDeliveryManScreen, CollectedCashFromDeliveryManScreen, DeliveryManDetailsScreen, DeliveryManEarningViewAllScreen, DeliveryManListScreen, DeliveryManOrderListScreen, DeliveryManOverViewScreen, DeliveryManSetupScreen, DeliveryManWithdrawScreen, EmergencyContactScreen, NoDataScreen, TopDeliveryMAnScreen, WithdrawDetailsScreen
* sheet: CollectedCashFromDeliveryManDialog, CollectedCashFromDeliveryManDialogState
* action: addNewDeliveryMan, animateTo, clear, collectCashFromDeliveryMan, deleteDeliveryMan, deliveryManListURI, deliveryManStatusOnOff, deliveryManWithdrawApprovedDenied, getDeliveryCollectedCashList, getDeliveryManDetails, getDeliveryManEarningList, getDeliveryManOrderHistoryLogList, getDeliveryManOrderList, getDeliveryManReviewList, getDeliveryManWithdrawDetails, getDeliveryManWithdrawList, getTopDeliveryManList, getUserToken, isPasswordValid, pickImage, removeImage, setCountryDialCode, setIdentityType, setIndex, setIndexForTabBar, showHidePass, validPassCheck
* address: baseUrl, deliveryManListUri, getDeliveryManUri
* field: _balanceController, _deliveryManChargeTextEditingController, _expectedDeliveryDateTextEditingController, _thirdPartyShippingNameTextEditingController, _thirdPartyShippingTrackingIdTextEditingController, addressController, confirmPasswordController, emailController, firstNameController, lastNameController, noteController, passwordController, phoneController, searchController

### emergency_contract

* word: add, contact_added_successfully, contact_name, contact_name_is_required, contact_updated_successfully, delete, edit, emergency_contact, phone, phone_is_required, search, update
* page: EmergencyContactScreen, NoDataScreen
* action: addNewEmergencyContact, deleteEmergencyContact, getEmergencyContactList, getEmergencyContactListSearch, setCountryDialCode, statusOnOffEmergencyContact, toggleIsSearchActive
* field: contactNameController, phoneController, searchController

### finance_control

* word: a_price_below_this_is_refused_before_it_is_saved, applies_to_your_own_edits_bulk_changes_and_rules, does_it_add_up, effective_rate, enforce_this_floor, fee_simulator, fee_simulator_explained, first_price, minimum_margin_over_cost_percent, money_and_pricing, never_sell_below_this_price, no_rate_to_show_on_a_free_line, not_included, not_recorded_yet, only_applies_to_products_with_a_recorded_cost, price_floor, price_history, products_have_a_recorded_cost, work_it_out
* page: FinanceControlScreen
* action: load
* address: sellerFinanceUri

### home

* word: business_analytics, cancelled, commission_given, completed_orders, confirmed, delivered, earning_statistic, earnings, failed_title, no_statistics_generated_yet, orders, out_for_delivery, pending, processing, returned
* page: HomePageScreen, MostPopularProductScreen, NotificationScreen, OrderDetailsScreen, TopSellingProductScreen
* sheet: TutorialFlowDialogWidget
* action: addListener, apiLanguageCode, dispose, forward, getActivities, getAnalyticsFilterData, getCategoryWiseShippingMethod, getColorList, getDashboardRevenueData, getInsights, getMostPopularProductList, getNotificationList, getOrderList, getReviewList, getSelectedShippingMethodType, getSellerCenterOverview, getStockLimitStatus, getStockOutProductList, getTopDeliveryManList, getTopSellingProductList, refresh, refreshGrant, refreshMarkets, refreshPlatformDefault, removeListener, setAnalyticsFilterName, setAnalyticsFilterType, setIndex, setRevenueFilterName, setRevenueFilterType, setShowCookie

### inventory

* word: add, apply, correct_stock, current_stock, default, expires, inventory, no_stock_movements_yet, note_optional, out_of_stock, products, quantity, remove, running_low, stock_movements, warehouses, will_become
* page: InventoryScreen, NoDataScreen
* sheet: StockAdjustSheet
* action: dispose
* address: inventoryAdjustUri, inventoryBatchesUri, inventoryMovementsUri, inventoryOverviewUri, inventoryWarehousesUri
* field: _noteController, _quantityController

### language

* word: language, select_language
* page: ChooseLanguageScreen
* action: setLanguage

### maintenance

* word: any_query_feel_free_to_call, maintenance_body, maintenance_title
* page: AuthScreen, DashboardScreen, MaintenanceScreen
* action: initConfig, isLoggedIn, removeMaintenanceContext, setMaintenanceContext

### menu

* word: about_us, add_product, analytics, app_and_policies, automation, bank_info, brands, bulk_operations, cancellation_policy, catalog_and_sales, clearance_sale, control_tower, coupons, deliveryman, finance_and_reports, if_once_you_delete_your, inbox, inventory, logout, money_and_pricing, more, my_shop, need_to_sign_in_again, no, order_report, orders_and_operations, payouts, please_check_before_delete_your, pos, privacy_policy, product_report, products, profile, refund, refund_policy, restock, return_policy, returns, reviews, security_centre, seller_center, settings, shop_and_account, statement, stock_report, terms_and_condition, vat_management, verification, wallet, want_to_delete_account, want_to_sign_out, warning, yes
* page: AddProductTabView, AnalyticsScreen, AuthScreen, AutomationScreen, BankInfoScreen, BrandClaimsScreen, BulkJobsScreen, ClearanceSaleScreen, ControlTowerScreen, CouponListScreen, DeliveryManSetupScreen, FinanceControlScreen, HtmlViewScreen, InboxScreen, InventoryScreen, MoreScreen, OrderReportScreen, PayoutsScreen, ProductReportScreen, ProductReviewScreen, RefundScreen, RestockListScreen, ReturnsScreen, ScorecardScreen, SecurityScreen, SettingsScreen, ShopScreen, StatementScreen, StockReportScreen, VatManagementScreen, VerificationScreen, WalletScreen
* sheet: CustomBottomSheetWidget, DeleteAccountWarningDialogWidget, SignOutConfirmationDialogWidget
* action: clearSharedData, deleteCustomerAccount, removeCookies
* permission: unrestricted

### more

* page: HtmlViewScreen

### notification

* word: note, notification, notification_message, notification_note, visit
* page: NoDataScreen, NotificationScreen
* sheet: NotificationDialog
* action: getNotificationList, seenNotification
* address: baseUrl

### order

* word: additional_delivery_man_fee, address_line_02, address_updated_successfully, all, cancelled, city, confirmed, contact_person_name, contact_person_number, delivered, delivery_address, delivery_man_charge, delivery_type, deliveryman, enter_contact_person_name, enter_contact_person_number, expected_delivery_date, failed, my_order, no_order_found, no_results_found, order_is_delivered_you_cant_change_delivery_man, out_for_delivery, pending, processing, returned, search_location, select_delivery_man, select_location, third_party_delivery_service, third_party_delivery_tracking_id, update_address, zip
* page: EditAddressScreen, NoDataScreen, OrderScreen, SelectLocationScreen
* sheet: LocationSearchDialogWidget, OrderListFilterBottomSheet
* action: dispose, editShippingAndBillingAddress, emptyCustomerTextField, findAddress, getOrderDetails, move, resetCustomerId, searchLocation, selectDate, setDeliveryTypeIndex, setIndex, setLocation, updateInitialPosition, updatePosition
* address: geocodeUri, orderListUri, placeDetailsUri, searchLocationUri
* field: _cityController, _contactPersonEmailController, _contactPersonNameController, _contactPersonNumberController, _locationController, _locationTextEditingController, _zipCodeController

### order_details

* word: after_editing_the_order_amount_has_increased, amount_due, another_payment_info, available_on, before_switching_this_order_to_cash_on_delivery, billing_address, billing_summery, canceled, cash_on_delivery_cod, change_amount, change_request, choose_file, clear_filter, close, completed_service_picture, confirmed, coupon_discount, customer, customer_info, customer_payment_info, date, date_type, delivered, deliveryman_information, digital_product_uploaded_successfully, discount, download, due, earning_not_recorded_yet, edit_by, edit_log, edit_order_amount_settlement, edit_this_order, end_date_should_not_before_start_date, expense_bearer_admin, expense_bearer_vendor, extra_discount, failed, file_already_downloaded, filter, filter_data, from, guest_customer, has_due_amount, has_return_amount, hours, hours_left_to_process, in_change_ready_for_the_customer, in_change_when_making_the_delivery, invalid_file_type, invoice_download_failed, invoice_downloaded_successfully, location, make_sure_you_have_saved_all_changes, maximum_image_size, need_to_return, no_location_available, only_pos_orders, only_website_orders, order, order_amount, order_containing_only_digital, order_date_details, order_is_late_by, order_note, order_setup, order_status, order_timeline, order_type, order_verification_code, out_for_delivery, packaging, paid, paid_amount, paid_by, pay_by, payment, payment_method, payment_status, pending, please_bring, please_confirm_offline_payment, please_ensure_the_deliveryman_has, please_enter_delivery_incentive, please_enter_delivery_service_name, please_enter_tracking_id, please_select_delivery_man, please_select_start_and_end_date, pos_order_small, product_download_failed, product_downloaded_successfully, product_list, product_not_uploaded_yet, qty, receiving_account_details, referral_discount, regular, returned, same_as_shipping_address, select_customer, select_date, sending_account_details, shipment_on_hold, shipping_address, shipping_fee, show_on_map, show_order_for, sub_total, switch_to_cash_on_delivery, switch_to_cod, tax, the_order_amount_was_reduced_after_editing, the_reason_was_not_recorded, there_is_no_change_to_update, third_party_delivery_service, third_party_delivery_tracking_id, third_party_information, this_order_was_placed_with_the_inhouse_shipping, this_payment_has_not_been_verified_yet, to, total_amount, total_bill_has_been_updated_after, unpaid, update, updated_successfully, upload, vendors_are_not_allowed_to_edit, you_receive, your_earning, your_order_is
* page: CustomerSearchScreen, DashboardScreen, EditAddressScreen, EditProductScreen, NoDataScreen, OrderDetailsScreen
* sheet: CustomConfirmationDialogWidget, ImageDialogWidget, OrderListFilterBottomSheet, OrderSetupBottomSheet, ShowOnMapDialogWidget
* action: clear, emptyOrderDetails, getAddressForMap, getDeliveryManList, getOrderBreakdown, getOrderDetails, getOrderInvoice, getOrderList, getShipmentHolds, getUserToken, initConfig, initFilterData, initializeOrderSetupModel, productDownload, resetFilters, selectFilterDate, setDeliveryTypeIndex, setPaymentMethodIndex, setPriceRange, setSelectedFileName, setUpOrder, switchToCod, uploadReadyAfterSellDigitalProduct
* address: baseUrl
* field: maxPriceController, minPriceController, subFolderPathCtrl

### order_edit

* word: add_to_cart, after_editing_the_price_will_be_updated_to_the_latest, brand, cancel, cannot_delete_all_product, category, color, digital_product_not_allowed, edit_product, enter_somethings, minimum_order_quantity_is, order, out_of_stock, products_list, quantity, search_products, stock, this_shop_is_close_now, total_amount_text, total_price, update_cart, vat_tax_others
* page: EditProductScreen
* sheet: EditProductCartBottomSheetWidget, EditProductCartBottomSheetWidgetState
* action: addToCart, apiLanguageCode, clear, editOrderSubmit, editOrderValidation, emptySearchListAddList, getOrderDetails, getSearchProductList, initData, removeFormCart, setCartVariantIndex, setCartVariationIndex, setProductToCart, setQuantity, setQuantityBottomSheet, updateQuantity
* field: searchController

### platform_admin

* word: active, approved, cancel, canceled, confirm, confirmed, connected, connection_failed_message, connection_failed_title, currency, delivered, dismiss, enter_email_address, enter_password, enter_valid_email, export, failed, inventory, logout, order_id, orders, out_for_delivery, out_of_stock, overview, password, password_hint, pending, platform_admin_access_ends, platform_admin_accounting, platform_admin_accounts, platform_admin_action_alerts_entities, platform_admin_action_alerts_view, platform_admin_action_audit_logs_view, platform_admin_action_audit_pruned, platform_admin_action_auth_login, platform_admin_action_auth_login_failed, platform_admin_action_auth_logout, platform_admin_action_auth_mfa_challenge, platform_admin_action_auth_mfa_failed, platform_admin_action_auth_mfa_locked, platform_admin_action_grant_created, platform_admin_action_grant_reactivated, platform_admin_action_grant_revoked, platform_admin_action_grant_updated, platform_admin_action_markets_view, platform_admin_action_me_view, platform_admin_action_mfa_confirm_failed, platform_admin_action_mfa_confirmed, platform_admin_action_mfa_enrolled, platform_admin_action_mfa_recovery_code_used, platform_admin_action_mfa_reset, platform_admin_action_mfa_status, platform_admin_action_overview_view, platform_admin_action_session_evicted, platform_admin_action_session_grant_expired, platform_admin_action_session_idle_ended, platform_admin_action_session_revoke, platform_admin_action_sessions_end_others, platform_admin_action_sessions_list, platform_admin_action_tokens_revoked, platform_admin_activation_state, platform_admin_alert_acknowledged, platform_admin_alert_acknowledged_by, platform_admin_alert_approvals_pending, platform_admin_alert_books_need_a_person, platform_admin_alert_carriers_failing, platform_admin_alert_channels_failing, platform_admin_alert_legal_not_ready, platform_admin_alert_orders_pending_too_long, platform_admin_alert_over, platform_admin_alert_payments_stuck, platform_admin_alert_payments_unreconciled, platform_admin_alert_shop_issues_open, platform_admin_alert_stock_oversold, platform_admin_alert_stock_zero, platform_admin_alert_webhooks_failing, platform_admin_alerts, platform_admin_alerts_none, platform_admin_all_markets, platform_admin_app_too_old, platform_admin_app_too_old_hint, platform_admin_approve_seller_task, platform_admin_ask, platform_admin_ask_for_a_stock_review, platform_admin_assign, platform_admin_assign_support_issue, platform_admin_assignee_id, platform_admin_assignee_id_hint, platform_admin_audit_admin, platform_admin_audit_device, platform_admin_audit_empty, platform_admin_audit_log, platform_admin_audit_operator, platform_admin_audit_status, platform_admin_audit_you, platform_admin_back_to_all_markets, platform_admin_billed, platform_admin_books, platform_admin_campaigns, platform_admin_can_quote_delivery, platform_admin_capability_not_allowed, platform_admin_carriers, platform_admin_choose_what_to_open, platform_admin_clear_setting, platform_admin_combined, platform_admin_configuration_one_market, platform_admin_connections, platform_admin_coupons_of_this_market, platform_admin_customer_service, platform_admin_delivery_asked_before_selling, platform_admin_delivery_charged_per_product, platform_admin_delivery_no_method, platform_admin_delivery_not_asked, platform_admin_delivery_one_set_of_methods, platform_admin_delivery_ready, platform_admin_device_already_forgotten, platform_admin_device_android, platform_admin_device_ios, platform_admin_device_name_hint, platform_admin_device_no_push_token, platform_admin_device_not_a_phone, platform_admin_device_platform_unknown, platform_admin_device_registered, platform_admin_device_registered_at, platform_admin_device_topics, platform_admin_devices, platform_admin_devices_none, platform_admin_devices_server_topics, platform_admin_end_other_sessions, platform_admin_end_other_sessions_question, platform_admin_end_session, platform_admin_end_session_question, platform_admin_enter_device_name, platform_admin_expires, platform_admin_export_empty, platform_admin_export_market_not_recorded, platform_admin_export_market_not_recorded_hint, platform_admin_export_orders, platform_admin_export_rows, platform_admin_export_watermark_note, platform_admin_failed_carrier_events, platform_admin_failed_payment_events, platform_admin_failed_shop_deliveries, platform_admin_failed_webhook_events, platform_admin_failing, platform_admin_forget_device, platform_admin_forget_device_question, platform_admin_four_figures, platform_admin_fulfillment_in_house, platform_admin_fulfillment_unknown, platform_admin_grandfathered, platform_admin_has_methods_of_its_own, platform_admin_health, platform_admin_holds, platform_admin_holds_not_recorded, platform_admin_in_house_products, platform_admin_included_never_written, platform_admin_included_not_written, platform_admin_integrations, platform_admin_inventory_none_recorded, platform_admin_inventory_one_market, platform_admin_issues, platform_admin_last_posted, platform_admin_last_success, platform_admin_last_used, platform_admin_late, platform_admin_latest_order, platform_admin_legal_not_ready, platform_admin_legal_ready, platform_admin_level_not_allowed, platform_admin_level_not_allowed_hint, platform_admin_lifecycle_draft, platform_admin_lifecycle_paused, platform_admin_lifecycle_ready, platform_admin_live, platform_admin_load_more, platform_admin_logistics_one_market, platform_admin_market_active, platform_admin_market_ae, platform_admin_market_bh, platform_admin_market_inactive, platform_admin_market_kw, platform_admin_market_not_allowed, platform_admin_market_note, platform_admin_market_notes, platform_admin_market_notes_choose_market, platform_admin_market_notes_explainer, platform_admin_market_om, platform_admin_market_qa, platform_admin_market_sa, platform_admin_market_settings, platform_admin_market_settings_choose_market, platform_admin_market_settings_not_in_scope, platform_admin_marketplace_accounts, platform_admin_marketplace_accounts_on, platform_admin_marketplace_orders_not_counted, platform_admin_method_not_recorded, platform_admin_methods_kept_per_market, platform_admin_mfa_back_to_sign_in, platform_admin_mfa_code_hint, platform_admin_mfa_enter_code, platform_admin_mfa_enter_recovery, platform_admin_mfa_expired, platform_admin_mfa_recovery_code, platform_admin_mfa_recovery_hint, platform_admin_mfa_recovery_low, platform_admin_mfa_recovery_low_advice, platform_admin_mfa_recovery_none, platform_admin_mfa_subtitle_recovery, platform_admin_mfa_subtitle_totp, platform_admin_mfa_title, platform_admin_mfa_totp, platform_admin_mfa_tries_left, platform_admin_mfa_tries_used, platform_admin_mfa_use_code, platform_admin_mfa_use_recovery, platform_admin_mfa_verify_button, platform_admin_mfa_wrong_code, platform_admin_money_received, platform_admin_my_markets, platform_admin_net_settled, platform_admin_never_posted, platform_admin_never_succeeded, platform_admin_next_text_takes_effect, platform_admin_no_access, platform_admin_no_alerts, platform_admin_no_conversion_rate, platform_admin_no_conversion_rule, platform_admin_no_fulfillment_sources, platform_admin_no_health, platform_admin_no_inventory, platform_admin_no_legal_entity, platform_admin_no_market_notes, platform_admin_no_markets, platform_admin_no_order_currency, platform_admin_no_order_payment, platform_admin_no_order_tax, platform_admin_no_orders, platform_admin_no_other_sessions, platform_admin_no_products, platform_admin_no_returns, platform_admin_no_seller_task_decisions, platform_admin_no_sellers, platform_admin_no_sessions, platform_admin_no_settlement_ledger, platform_admin_no_stock_reviews, platform_admin_no_support_issues, platform_admin_not_available, platform_admin_not_ready, platform_admin_not_used_yet, platform_admin_nothing_behind_the_alert, platform_admin_one_set_for_the_platform, platform_admin_only_what_the_alert_counted, platform_admin_open_alerts, platform_admin_open_market, platform_admin_open_shop_issues, platform_admin_order_lines, platform_admin_orders_and_returns, platform_admin_orders_company_not_recorded, platform_admin_orders_company_not_recorded_hint, platform_admin_orders_in_window, platform_admin_orders_one_market, platform_admin_orders_unpriced, platform_admin_other_sessions_ended, platform_admin_overdue_postings, platform_admin_own_books, platform_admin_paid_orders, platform_admin_pending_approvals, platform_admin_pending_fulfilment, platform_admin_policies, platform_admin_pools, platform_admin_pools_not_recorded, platform_admin_postings_needing_a_person, platform_admin_product_low, platform_admin_product_number, platform_admin_product_oversold, platform_admin_products_one_market, platform_admin_queued_postings, platform_admin_rate_date, platform_admin_rate_source, platform_admin_reconciliation_breaks, platform_admin_record_not_kept, platform_admin_refund_requests, platform_admin_refund_requests_pending, platform_admin_register_this_phone, platform_admin_report_one_market, platform_admin_required_documents, platform_admin_restricted_view, platform_admin_return, platform_admin_return_product, platform_admin_returns_one_market, platform_admin_returns_still_open, platform_admin_sales_channels, platform_admin_sales_not_shown, platform_admin_sales_order_currency_not_recorded, platform_admin_save_setting, platform_admin_saved_copy, platform_admin_scopes_not_enforced, platform_admin_scopes_not_recorded, platform_admin_second_factor, platform_admin_seller_task_approvals, platform_admin_seller_task_reason, platform_admin_seller_task_shop, platform_admin_seller_tasks_choose_market, platform_admin_seller_tasks_explainer, platform_admin_seller_tasks_not_enforced, platform_admin_seller_tasks_not_in_scope, platform_admin_sellers_one_market, platform_admin_selling_company, platform_admin_session_already_ended, platform_admin_session_ended, platform_admin_setting_changed, platform_admin_setting_cleared, platform_admin_setting_never_set, platform_admin_settled, platform_admin_settlements_count, platform_admin_severity_all, platform_admin_severity_critical, platform_admin_severity_info, platform_admin_severity_warning, platform_admin_shop_not_named, platform_admin_shop_staff_granted_this_market, platform_admin_shops_granted_this_market, platform_admin_short_units, platform_admin_sign_in_button, platform_admin_sign_in_entry, platform_admin_sign_in_failed, platform_admin_sign_in_subtitle, platform_admin_sign_out_here, platform_admin_sign_out_question, platform_admin_signed_in_as, platform_admin_signed_in_at, platform_admin_sold, platform_admin_sold_tax_included, platform_admin_staff_hold_this_market, platform_admin_staff_reach_every_market, platform_admin_state_is_the_default, platform_admin_state_recorded_at, platform_admin_step_up_required, platform_admin_step_up_required_hint, platform_admin_stock_inventory_not_recorded, platform_admin_stock_limit, platform_admin_stock_low, platform_admin_stock_oversold, platform_admin_stock_oversold_units, platform_admin_stock_pools, platform_admin_stock_pools_short, platform_admin_stock_pools_short_units, platform_admin_stock_reserved_holds, platform_admin_stock_reserved_units, platform_admin_stock_review_note, platform_admin_stock_review_writes_no_stock, platform_admin_stock_reviews, platform_admin_stock_reviews_choose_market, platform_admin_stock_zero, platform_admin_stop_browse_only, platform_admin_stop_maintenance, platform_admin_stop_mode, platform_admin_stop_redirect, platform_admin_storefront_path, platform_admin_storefronts_enabled, platform_admin_storefronts_off, platform_admin_stuck_payments, platform_admin_support_issue, platform_admin_support_issue_assigned_to, platform_admin_support_issue_unassigned, platform_admin_support_issues, platform_admin_support_issues_choose_market, platform_admin_support_issues_waiting, platform_admin_support_not_per_market, platform_admin_tax_inside, platform_admin_tax_is_a_summary, platform_admin_tax_on_top, platform_admin_tax_recorded, platform_admin_theme, platform_admin_theme_asked_before_selling, platform_admin_theme_no_published, platform_admin_theme_not_asked, platform_admin_theme_ready, platform_admin_theme_ready_reason, platform_admin_this_device, platform_admin_title, platform_admin_took, platform_admin_trading_as, platform_admin_try_again_at, platform_admin_try_again_later, platform_admin_unattributed, platform_admin_unattributed_explanation, platform_admin_unattributed_title, platform_admin_unpaid_orders, platform_admin_updated, platform_admin_where_stock_ships_from, platform_admin_who_may_work_here, platform_admin_window_30, platform_admin_window_7, platform_admin_window_92, platform_admin_window_cut, platform_admin_window_days, platform_admin_withhold_seller_task, platform_admin_write_market_note, processing, products, refunded, rejected, reports, reserved, retry, returned, returns, see_more, seller, sessions, settings, shipping, shop_name, show_all, something_went_wrong, stock, webhooks
* page: PlatformAdminAlertsScreen, PlatformAdminAuditScreen, PlatformAdminConfigurationScreen, PlatformAdminHealthScreen, PlatformAdminHomeScreen, PlatformAdminInventoryScreen, PlatformAdminLogisticsScreen, PlatformAdminMarketNotesScreen, PlatformAdminMarketSettingsScreen, PlatformAdminOrdersScreen, PlatformAdminOverviewScreen, PlatformAdminProductsScreen, PlatformAdminReportScreen, PlatformAdminReturnsScreen, PlatformAdminSecondFactorScreen, PlatformAdminSellerTaskApprovalsScreen, PlatformAdminSellersScreen, PlatformAdminSessionsScreen, PlatformAdminShellScreen, PlatformAdminSignInScreen, PlatformAdminStockReviewsScreen, PlatformAdminSupportIssuesScreen, PlatformAlertPage, PlatformAuditPage, PlatformInventoryPage, PlatformMarketNotePage, PlatformMarketSettingsPage, PlatformOrderPage, PlatformProductPage, PlatformReturnPage, PlatformSellerPage, PlatformSellerTaskApprovalPage, PlatformStockReviewPage, PlatformSupportIssuePage
* sheet: AlertDialog, CustomConfirmationDialogWidget, PlatformAdminStepUpDialog, SimpleDialog, SimpleDialogOption
* action: acknowledgeAlert, addListener, askForAStockReview, assignSupportIssue, can, canOpen, canOpenMarket, cancelSecondFactor, changeMarketSetting, decideSellerTask, dispose, endOtherSessions, endSession, expireSecondFactorIfOver, exportOrders, follow, forgetDevice, isAtLeast, loadAlerts, loadAuditLog, loadConfiguration, loadDevices, loadHealth, loadInventory, loadLogistics, loadMarketNotes, loadMarketSettings, loadOrders, loadOverview, loadProducts, loadReport, loadReturns, loadSellerTaskApprovals, loadSellers, loadSessions, loadStockReviews, loadSupportIssues, marketInfo, narrowingOf, onAppBackgrounded, onAppResumed, opensItsMarket, registerThisDevice, removeListener, restoreSession, selectAlertSeverity, selectMarket, selectWindow, showAll, signIn, signOut, stepUp, verifySecondFactor, waysFrom, writeMarketNote
* address: baseUrl

### pos

* word: ENTER_MOBILE_NUMBER, add, add_new_customer, added_cart_successfully, added_to_cart, address, address_is_required, amount, apply, bill_summery, billing_section, cancel, cart_product_list, category_wise_filter, change_amount, city, city_is_required, clear, click_to_connect, close, color, confirm_purchase, connected, country, country_is_required, coupon_code, coupon_code_hint, coupon_discount, customer_information, days_waited, details, discount_amount, discount_amount_must_be_grater_then, discount_cant_greater_than_order_amount, discount_hint, discount_percentage, discount_type, edit_discount, email_address, email_is_ot_valid, email_is_required, email_name_is_required, extra_discount, extra_discount_added_successfully, extra_discount_exceeds, first_name, first_name_is_required, hold, hold_Id, hold_orders, insufficient_balance, invoice, invoice_number, item, items, last_name, last_name_is_required, minimum_quantity_1, name, no, no_hold_order, no_internet_connection, no_item_in_your_cart, no_product_found, no_thermal_printer_connected, order_placed_successfully, orders_with_digital_products, out_of_stock, paid_amount, paid_amount_cannot_less_then_order_amount, paid_amount_cannot_zero, paid_by, paired_bluetooth, payment_method, phone, phone_is_required, phone_no, place_order, please_enable_your_location_and_bluetooth_in_your_system, please_select_a_category_to_filter, please_select_at_least_one_product, price, print, print_invoice, printing, product_discount, product_info, product_list, product_not_found, product_type, qty, quantity, quantity_updated, reason, remove_from_cart_successfully, remove_sale, remove_sale_confirmation, reset, resume, retry, sale_had_been_recorded, sale_overdue, sale_saved_offline, sale_was_not_written_off, sales_not_sent, sales_not_sent_explained, sales_waiting_too_long, scan_country_ae, scan_country_bh, scan_country_kw, scan_country_om, scan_country_qa, scan_country_sa, scan_item_or_add_from_item, scan_market_unavailable, scan_open_product_list, scan_shared_code_choose_country, scan_shared_code_open_list, scan_shared_code_title, search, search_by_customer_name, search_customer, select, sl, something_went_wrong, stock_out, subtotal, tax, thank_you, total, total_price, unsynced_sales, vat, working_offline, write_off_sale, write_off_sale_explained, yes, your_hold_orders, your_wallet_balance_is_less_then_order_amount, zip_code, zip_is_required
* page: AddNewCustomerScreen, CustomerSearchScreen, HoldOrderScreen, InVoicePrintScreen, InVoiceScreen, NoDataScreen, POSProductScreen, PosScreen, ProductListMenuScreen
* sheet: AlertDialog, AmbiguousCodeSheetWidget, CartBottomSheetWidget, CartBottomSheetWidgetState, CategoryFilterBottomSheetWidget, ConfirmPurchaseDialogWidget, CouponDialogWidget, ExtraDiscountAndCouponDialogWidget, FailedSalesSheet, InvoiceDialogWidget, ProductSearchDialogWidget, WriteOffSaleDialog
* action: addNewCustomer, addToCart, addToHoldUserList, apiLanguageCode, applyCouponCodeAndExtraDiscount, calculateHoldOrderPrice, calculateInvoiceProductDiscount, calculateInvoiceProductPrice, calculateProductPrice, capture, checkWalletAmount, clear, clearCardForCancel, containsNumberExceptZero, emptyCategoryList, getBluetoothMacAddress, getCartIndexByUserId, getCategoryList, getCouponCustomerList, getCouponDiscount, getCustomerList, getInvoiceData, getOrderList, getPosProductList, getSearchedPosProductList, getShopInfo, getTaxAmount, initData, initDigitalVariationIndex, initTempCartData, isFilterReset, isLoggedIn, placeOrder, removeCartItem, removeFromCart, removeModifiedTax, resetUserCard, resumeHoldOrder, searchCustomer, setBluetoothMacAddress, setCartVariantIndex, setCartVariationIndex, setCouponCodeAndAmount, setCouponCustomerIndex, setCurrentCartCustomerInfo, setCustomerInfo, setDiscountTypeIndex, setExtraDiscountAmount, setPaidAmountles, setPaymentTypeIndex, setQuantity, setSelectedCategoryForFilter, setSelectedDiscountType, setUpdatePaidAmount, shoHideDialog, updateQuantity
* address: customerSearchUri, placeOrderUri, sellerPrincipalUri, unsentSaleWriteOffUri
* field: _collectedCashController, _couponController, _customerWalletController, _extraDiscountController, _paidAmountController, _searchCustomerController, searchController

### product

* word: active, add_new, all, are_you_sure_want_to_delete_this_product, author, brand, category, clear_filter, click_to_view, customer_not_available, delete, digital, dont_show_again, edit, filter, filter_data, in_stock, inactive, limited_stocks, max, min, more_products_have_low_stock, most_popular_products, no_product_found, order, physical, product_deleted_successfully, product_list, product_status, product_type, product_variations, publisher, review_reply, search_by_product_name, sold, sorting, statuss, stock_out, stock_out_product, there_isnt_enough_quantity, this_product_is_low, top_selling_products, total_quantity, update_quantity, variation, view_less, view_more, view_reply, warning
* page: AddProductTabView, BarCodeGenerateScreen, DashboardScreen, MostPopularProductScreen, NoDataScreen, ProductDetailsScreen, ProductListMenuScreen, ProductListScreen, ReviewReplyScreen, StockOutProductScreen, TopSellingProductScreen
* sheet: ConfirmationDialogWidget, ImageDialogWidget, LimitedStockQuantityUpdateDialogWidget, ProductFilterBottomSheet, QuantityUpdateDialogWidget
* action: addColorCode, addListener, addVariant, apiLanguageCode, calculateVariationQuantity, ceil, clearFilterData, deleteProduct, dispose, emptySellerProduct, getAttributeList, getBrandList, getColorList, getMostPopularProductList, getSellerInfo, getSellerProductList, getStockOutProductList, getTopSellingProductList, initFilterData, initVariationController, onChangeAuthorIds, onChangeBrandIds, onChangePublisherIds, onClearAuthorIds, onClearBrandIds, onClearPublisherIds, onToggleAuthorSeeMore, onTogglePublishingHouseSeeMore, removeListener, reviewStatusOnOff, setAttribute, setBarCodeQuantity, setCurrentStock, setFilterIsActive, setFilterSortIndex, setOffset, setPriceRange, setPriceRangeValidity, setSelectedProductType, setShowCookie, setShowCookies, showBottomLoader, toggleBrandSeeMore, toggleCategoryChecked, toggleCategorySeeMore, toggleSubCategoryChecked, toggleSubSubCategoryChecked, updateProductQuantity, where
* address: brandUri, categoryUri, deleteProductUri, sellerProductUri, stockOutProductUri
* field: _stockQuantityController, maxPriceController, minPriceController, searchController

### product_details

* word: approved, average, below_average, brand, category, current_stock, denied, denied_note, description, discount, download_now, download_preview_file, edit_product, excellent, file_already_downloaded, general_information, good, meta_description_not_found, meta_title_not_found, new_request, no_description, no_reviews_found, no_title, poor, price_information, product_details, product_download_failed, product_downloaded_successfully, product_seo_and_meta_data, product_sku, product_type, product_unit, product_video, review_list, reviews, see_less, see_more, see_preview, shipping_cost, status_updated_successfully, stock, tax, title_and_description, title_text, unit_price, variation, youtube_video_link
* page: AddProductTabView, NoDataScreen, ProductDetailsScreen
* action: addListener, apiLanguageCode, dispose, getCategoryList, getProductDetails, getProductWiseReviewList, initialize, networkUrl, pause, play, previewDownload, productDownload, productStatusOnOff, removeListener, setLooping, updateVisibleProductDescription
* field: subFolderPathCtrl

### profile

* word: app_version, bank_info, change_something_to_update, confirm_password, dark_theme, delete_account, earned, edit_profile, enter_first_name, enter_phone_number, enter_valid_password, first_name, last_name, light_theme, my_profile, orders, password, password_be_at_least, password_did_not_match, products, settings, shipping_method, update_profile, updated_successfully
* page: BankInfoScreen, CategoryWiseShippingScreen, OrderWiseShippingScreen, ProfileScreen, SettingsScreen
* sheet: SignOutConfirmationDialogWidget
* action: adoptSessionToken, getSellerInfo, getUserToken, isPasswordValid, showHidePass, toggleTheme, updateUserInfo, validPassCheck
* address: baseUrl, sellerUri
* field: _confirmPasswordController, _firstNameController, _lastNameController, _passwordController, _phoneController

### refund

* word: all, all_time, approve, approved, are_you_sure_want_to_approve, are_you_sure_want_to_reject, billing_summery, change_log, coupon_discount, custom_date, customer_account_was_deleted_you_cant_update_status, customer_information, deliveryman_contact_details, no_refund_request_found, note_required, order_date_details, order_id_small, order_type, payment_method, payment_status_title, pending, pos_order_small, product_discount, product_list, product_price, product_tax, qty, reason, referral_discount, refund, refund_details, refund_id, refund_reason, refunded, regular, reject, rejected, subtotal, successfully_updated_refund_status, this_month, this_week, today, total_refund_amount
* page: DashboardScreen, NoDataScreen, RefundDetailsScreen, RefundScreen
* sheet: ConfirmationDialogWidget, ImageDialogWidget, VatFilterBottomSheet
* action: addListener, clear, dispose, emptyRefundDetailsModel, emptyRefundModel, getRefundList, getRefundReqInfo, getSingleRefundModel, removeListener, resetReviewData, setFilterActive, setIndex, setInitialResetButton
* address: refundListUri
* field: noteController

### reports

* word: active, all, best_selling_products, canceled, delivered, download, export_downloaded, export_failed, ongoing, order_amount, order_report, orders, payments_received, pending, product_report, products, products_listed_over_time, rejected, running_low, sales, settled_over_time, stock_report, total_orders, total_products
* page: NoDataScreen, OrderReportScreen, ProductReportScreen, StockReportScreen
* action: getOrderReport, getProductReport, getStockReport
* address: orderReportExportUri, orderReportPdfUri, orderReportUri, productReportExportUri, productReportUri, stockReportExportUri, stockReportUri

### restock

* word: all, apply, brand, cancel, clear_filter, end_date, filter_data, last_request, main_stock, ok, product_not_found, product_variations, quantity_updated_successfully, request_restock_request, restoke_request_date, search_by_product_info, start_date, stock, total_request, type_something_to_search_for_products, update, variation
* page: NoDataScreen, RestockListScreen
* sheet: ProductFilterDialog, ProductFilterDialogState, QuantityUpdateDialogWidget, RestockSheetWidget, RestockSheetWidgetState
* action: add, apiLanguageCode, calculateVariationQuantity, checkedToggleBrand, deleteRestockListItem, dispose, emptyReStockData, getAttributeList, getColorList, getRestockBrandList, getRestockProductList, getStockOutProductList, initVariationController, resetChecked, selectDate, setCurrentStock, setIndex, setSearchText, setSearching, updateRestockProductQuantity
* address: restockBrandListUri
* field: _searchController, _stockQuantityController, _totalQuantityController

### returns

* word: all, can_these_goods_be_sold_again, cancel, commission_on_a_refund_is_given_back, confirm, effect_on_your_balance, mark_in_transit, no_do_not_restock, no_returns_yet, quantity, reason, receive_return, reject, reject_return, return_details, returns, tracking_number_optional, yes, yes_restock
* page: NoDataScreen, ReturnDetailsScreen, ReturnsScreen
* sheet: AlertDialog
* action: getReturn, getReturns
* address: returnsUri

### review

* word: clear_filter, end_date_should_not_before_start_date, filter, filter_data, from, order_id, reply_added_successfully, review_details, review_id, review_reply, review_status_updated_successfully, reviews, search_by_product_name, select_all_fields, select_customer, select_date, select_start_and_end_time, submit, to, update_reply, write_a_review_reply, write_your_reply_here
* page: CustomerSearchScreen, NoDataScreen, ProductReviewScreen, ReviewFullViewScreen, ReviewReplyScreen
* sheet: ImageDialogWidget, ReviewFilterBottomSheetWidget
* action: apiLanguageCode, emptyCustomerTextField, emptyReplyText, filterReviewList, getCouponCustomerList, getCustomerList, getReviewList, getSellerProductList, resetCustomerId, resetReviewData, reviewStatusOnOff, searchReviewList, selectDate, setAllFieldSelected, setReviewProductIndex, setReviewStatusIndex
* address: productReviewUri
* field: reviewReplyController, searchController

### security

* word: a_change_here_takes_effect_on_the_next_request, a_key_is_shown_once_and_can_never_be_read_again, active, activity_log, add_endpoint, add_person, add_role, anybody_holding_this_role_keeps_their_account_and_loses_its_rights, anything_using_this_key_stops_working_immediately, api_keys, attempts, can_read_nothing, can_sign_in_and_do_nothing, cancel, confirm, copy, create, delete, deliveries, edit, email, failing_since, give_it_only_what_it_needs, i_have_saved_it, issue_key, it_is_not_shown_again, keys_and_webhooks, last_delivered, last_used, name, never_used, next_attempt, no_answer, no_endpoints_yet, no_keys_yet, no_role, no_roles_yet, nothing_has_been_sent_to_this_yet, nothing_recorded_yet, owner, people, recent_deliveries, remove, remove_this_person_from_the_shop, revoke, role, role_name, roles, save, saving, security_centre, send_test, show_all, sign_out_everywhere, signed_in_means_a_live_session_right_now, staff, switching_this_off_ends_their_session_now, the_record_of_what_was_sent_stays, we_call_these_when_something_happens_in_your_shop, webhooks, what_is_this_key_for, who_can_act_as_this_shop
* page: SecurityScreen, SellerScreen
* sheet: AlertDialog
* action: load
* address: sellerIntegrationsUri, sellerPrincipalUri, sellerSecurityUri
* permission: enabled, financeView, fromPrincipal, inventoryManage, ordersManage, ordersView, parse, productsManage, productsView, promotionsManage, reviewsView, shopSettingsManage, staffManage, unrestricted, values

### seller_center

* word: already_paid_out, amount, amount_exceeds_withdrawable_balance, analytics, available, balance_to_be_paid_from, bank_details_recently_changed, camera, cancel_payout_request, cancel_payout_request_confirmation, cancel_request, canceled, cancellation_rate, cart_adds, ceiling_is, choose_the_balance_to_be_paid_from, choose_the_market, default, delivered, document_number, document_type, enter_a_valid_amount, expires_at, failed, fulfillment_rate, gallery, kyc_required_for_payout_note, kyc_verification_required, lines_you_are_currently_over, max, moderation_strikes, most_viewed_products, new_orders_waiting, no_analytics_data_yet, no_document_submitted_yet, no_payout_request_yet, no_traffic_in_this_period, on_hold, open_sla_breaches, optional, orders, payout_currency, payout_history, payouts, pending, performance, product_views, products_await_restock, rating, refund_rate, request_payout, required_documents, return_rate, returned, revenue, reviews, seller_center, sessions, submit, submit_document, submitted_documents, total_balance, total_orders, verification, verification_status, view_to_cart_rate, views, visitors, withdrawable_balance
* page: AnalyticsScreen, NoDataScreen, PayoutsScreen, ScorecardScreen, VerificationScreen
* sheet: ConfirmationDialogWidget, RequestPayoutSheetWidget, SubmitDocumentSheetWidget
* action: cancelPayout, clear, dispose, getAnalytics, getPayouts, getSellerCenterOverview, getVerification, setPickedDocument
* address: sellerActivitiesUri, sellerAnalyticsUri, sellerCenterOverviewUri, sellerPayoutsUri, sellerScorecardUri, sellerVerificationSubmitUri, sellerVerificationUri
* field: _amountController, _numberController

### settings

* word: action, add_new, are_you_sure_want_to_delete_this_shipping_method, business_settings, cancel, choose_language, choose_shipping, cost, details, duration, enter_cost, enter_duration, enter_shipping_method_title, enter_title, save, select_shipping_method, settings, shipping, shipping_method_added_successfully, shipping_method_title, shipping_method_update_successfully, shipping_setting, sl, update
* page: ChooseLanguageScreen, NoDataScreen, OrderWiseShippingAddScreen, OrderWiseShippingScreen, SettingsScreen
* sheet: ChooseShippingDialogWidget, ConfirmationDialogWidget
* action: addShippingMethod, deleteShipping, dispose, getBusinessList, getSelectedShippingMethodType, getShippingList, getUserToken, iniType, initConfig, setFromSetting, setShippingMethodType, setShippingType, updateShippingMethod
* field: _costController, _durationController, _titleController

### shared

* word: VIEW_ALL, allowed_formats, amount, are_you_sure_want_to_delete_this_product, attribute, cancel, connected, enter_a_variant_name, enter_balance, enter_withdraw_amount, exceeds_maximum_allowed_size, export_failed, exported_successfully, failed_to_validate_file_size, failed_to_validate_file_type, file, file_size, invalid_file_type, just_now, loading, mb, minimum_amount, no, no_connection, no_variant_added_yet, note, nothing_found, ok, order_no, page, payment_options, percent, please_enter_amount, please_fill_all_the_field, price, quantity, reviews, see_more, select_attribute, select_withdraw_method, update, variant_already_exist, variation_wise_price, view_details, withdraw, withdraw_amount_should_be_grater_then, yes, yesterday, you_have_setup_any_payment_information
* page: AddProductTabView, AuthScreen, DashboardScreen, InboxScreen, LoginScreen, MaintenanceScreen, NoDataScreen, NotificationScreen, OrderDetailsScreen, PosScreen, ProductDetailsScreen, ProductListMenuScreen, RefundDetailsScreen, ShopScreen, SplashScreen, WalletScreen
* sheet: BottomSheetThemeData, BottomSheetTopBarWidget, ConfirmationDialogWidget, CustomBottomSheetWidget, CustomConfirmationDialogWidget, CustomEditDialogWidget, CustomEditDialogWidgetState, CustomTutorialDialog, ImageDialogWidget, ShowBottomSheetController, TutorialDialogController
* action: addListener, addVariant, apiLanguageCode, calculateVariationQuantity, clearSharedData, closeBottomSheet, deleteProduct, dispose, hasAttribute, initConfig, isLoggedIn, isMaintenanceModeScreen, isShowCookies, onIncomingChatMessage, openBottomSheet, removeListener, removeVariant, setCurrentLanguage, setDefaultPaymentMethod, setFirstTimeConnectionCheck, setMethodTypeIndex, setUnAuthorize, setVisibility, toggleAttribute, updateBalance, updateWithdrawRequest
* address: appHealthUri, baseUrl
* field: _balanceController

### shipping

* word: category_cost_updated_successfully, cost_per_product, multiply_with_qty, product_wise_delivery_note, save_update, shipping_method, shipping_method_deleted_successfully, shipping_method_updated_successfully, status_updated_successfully
* page: CategoryWiseShippingScreen, NoDataScreen, OrderWiseShippingScreen, ShippingMainScreen
* action: add, getCategoryWiseShippingMethod, getUserToken, iniType, initShippingType, setShippingCost, setShippingTypeIndex
* address: addShippingUri, deleteShippingUri, getShippingMethodTypeUri, getShippingUri, setShippingMethodTypeUri, shopUri, showShippingCostUri, updateShippingUri

### shop

* word:  *, *, 24_hours, active, add_new_payment_info, add_new_product, add_payment_info, address, all_products, approved, are_you_sure_want_to_delete_this_product, basic_info, business_setup_guideline, business_tin, cancel, change_something_to_update, check_all_method_field_is_empty, choose_the_market, click_to_add, contact_number, created_at, custom, customize_your_business_logo, default, delete, denied, do_you_want_to_make_your_store, do_you_want_to_make_your_store_unavailable, do_you_want_to_to_disable_the, do_you_want_to_to_enable_the, edit, edit_shop, end_date, end_date_is_required, end_date_should_not_before_start_date, enter_address, enter_contact_number, enter_first_name, exp, expire_date, file_download_failed, file_downloaded_successfully, free_delivery_over_amount, free_delivery_over_amount_is_empty, go_vacation_mode, here_you_can_configure_the_settings, if_you_turn_on_your, if_you_turn_on_your_shop, if_you_wish_to_reopen_your_shop, invalid_file_type, is_turned_off, logo_cover, manage_your_shop_decoration, mark_as_default, maximum_image_size, method_mame_is_empty, method_name, minimum_order_amount, my_shop, new_request, no, no_payment_info, note, offer_banner, ok, order_setup, orders, other_setup, payment_info, payment_method_added_successfully, payment_method_deleted_successfully, payment_method_list, payment_method_not, payment_status, please_select_payment_method, please_select_vacation_date_range, please_verify_your_payment, product_review, product_type, products, ratting, re_order_level, reorder_level_is_empty, reset, reviews, save, see_preview, select_date, select_payment_method, setup_store_mode, setup_vacation_mode, shop_availability_status, shop_cover, shop_details, shop_info_updated_successfully, shop_logo, shop_name, start_date, start_date_is_required, status_updated_successfully, statuss, store_availability, store_secondary_banner, taxpayer_identification_number, tin, tin_certificate, tin_file_size, to, turning_off_the_status_will, turning_on_the_status_will_activate, turning_on_the_status_will_deactivate, turning_on_this_status_will_make, type_your_note, until_i_change, update, update_shop, upload_file, vacation_duration_type, vacation_mode, vacation_mode_setup, vacation_note, vacation_note_is_too_large, yes, you_have_scheduled_shop, your_shop_is_currently, your_shop_is_running_up_do_date
* page: AddPaymentInfoScreen, AddProductTabView, BarCodeGenerateScreen, DashboardScreen, OtherSetupScreen, PaymentInfoScreen, ProductDetailsScreen, ShopScreen, ShopUpdateScreen, VacationModeScreen
* sheet: ConfirmationDialogWidget, StatusChangeBottomSheetWidget, VacationDialogWidget
* action: addListener, addPaymentInfo, apiLanguageCode, deletePaymentMethodStatus, deleteProduct, dispose, drive, forward, getPaymentInfoList, getPaymentMethodId, getPaymentWithdrawalMethodList, getSellerInfo, getSellerProductList, getShopInfo, getStockOutProductList, getUserToken, initConfig, of, pickImage, pickTinCertificateFile, pickTinExpireDate, previewDownload, removeListener, removeTinCertificateFile, resetPaymentInfoData, reverse, selectDateTime, set24HourVacation, setBarCodeQuantity, setDefaultPaymentMethod, setExpireDate, setFreeDeliveryStatus, setPaymentStatus, setSelectedPaymentMethod, setShopPageIndex, setVacationData, setVacationDurationType, setVacationStatus, shopVacation, updatePaymentMethodStatus, updateSelectedIndex, updateSetupGuideApp, updateShopInfo, updateTutorialFlow
* address: baseUrl, shopUri
* field: _addressController, _contactNumberController, _freeDeliveryOverAmountController, _methodNameController, _minimumOrderAmountController, _reOrderLevelController, _shopNameController, _tinNumberController, _vacationNoteController, freeDeliveryOverAmountController, minimumOrderAmountController, subFolderPathCtrl, textEditingController

### splash

* word: connection_failed_message, connection_failed_title, retry
* page: AuthScreen, DashboardScreen, MaintenanceScreen, NotificationScreen, SplashScreen, UpdateScreen
* action: getBusinessPagesList, initConfig, initShippingTypeList, setUnAuthorize
* address: businessPagesUri, configUri

### statement

* word: all, any_date, available_on, clear, download_csv, download_failed, order, pending, saved_to, statement, withdrawable_balance
* page: NoDataScreen, OrderDetailsScreen, StatementScreen
* action: getStatement
* address: statementExportUri, statementUri

### storefront

* word: choose_the_market, every_market, market, market_not_changed, market_paused, select_market, this_market_is_paused
* sheet: MarketPickerSheet
* action: apiLanguageCode, choose
* address: sellerMarketsUri, sellerPrincipalUri, storefrontsUri

### transaction

* word: amount, approve_note, are_you_sure_you_want, cancel, clear_filter, date, delete_request, denied_note, edit_info_bt, export_csv, id, note, request_time, select_date_range, status, transaction_id, transactions, withdraw_amount, withdraw_request, withdraw_request_deleted
* page: NoDataScreen, TransactionScreen
* sheet: BottomSheetTopBarWidget, ConfirmationDialogWidget, CustomEditDialogWidget
* action: applyDateRange, closeWithdrawRequest, getTransactionList, initMonthTypeList, initYearList, setIndex
* address: transactionUri
* field: searchController

### update

* word: can_not_launch, update, update_now, your_app_is_deprecated
* page: UpdateScreen

### vat_management

* word: date, end_date, end_date_should_not_before_start_date, export_csv, filter, filter_date, no_tax_report_found, order, order_amount, order_id, order_list, payment, payment_method, reports, reset, see_vat_collected_and_applied_on_transactions, select_date, select_start_and_end_time, start_date, status, tax, tax_included, total_order_amount, total_orders, total_vat_amount, vat_all_capital, vat_report
* page: ExpenseReportScreen, NoDataScreen, VatManagementScreen, VatReportScreen
* sheet: TaxDetailBottomSheetWidget, VatFilterBottomSheet
* action: dispose, getRefundList, getVatReportList, resetReviewData, selectDate, setFilterActive

### wallet

* word: balance_withdraw, collected_cash, commission_given, delivery_charge_earned, pending_withdrawn, total_collected_tax, view_all, wallet, withdraw, withdraw_history, withdraw_request_sent_successfully, withdraw_request_updated_successfully, withdrawn
* page: DashboardScreen, NoDataScreen, TransactionScreen, WalletScreen
* sheet: CustomEditDialogWidget
* action: getDashboardRevenueData, getSellerInfo, getShopInfo, getTransactionList, getWithdrawMethods, updateSetupGuideApp, updateTutorialFlow, updateWalletAmount

