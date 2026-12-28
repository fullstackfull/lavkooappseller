import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/tax_vat_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The taxes of the platform, and those a product is sold with.
class AddProductTaxController extends ChangeNotifier with TellsWhatWasNotRead {
  AddProductTaxController({required this.addProductServiceInterface});

  final AddProductServiceInterface addProductServiceInterface;

  List<TaxVatModel> _taxVatList = <TaxVatModel>[];
  List<TaxVatModel> get taxVatList => _taxVatList;

  List<TaxVatModel> _selectedTaxList = <TaxVatModel>[];
  List<TaxVatModel> get selectedTaxList => _selectedTaxList;

  Future<void> getTaxVatList() async {
    readsAgain();
    final ApiResponse answer = await addProductServiceInterface.getTaxVatList();
    if (answer.response?.statusCode == 200) {
      _taxVatList = <TaxVatModel>[
        for (final dynamic tax in answer.response!.data)
          TaxVatModel.fromJson(tax),
      ];
    } else {
      wasNotRead(answer);
    }
    notifyListeners();
  }

  /// The taxes [product] is sold with, or none for a new one.
  void setProductVatTax(List<TaxVats>? taxVats) {
    _selectedTaxList = <TaxVatModel>[
      for (final TaxVats of in taxVats ?? const <TaxVats>[])
        if (of.tax case final TaxVatModel tax) tax,
    ];
  }

  bool isSelected(TaxVatModel tax) => _selectedTaxList
      .any((TaxVatModel selected) => selected.id == tax.id);

  void addToSelectedTaxList(TaxVatModel tax) {
    if (!isSelected(tax)) _selectedTaxList.add(tax);
    notifyListeners();
  }

  void removeToSelectedTaxList(TaxVatModel tax) {
    _selectedTaxList
        .removeWhere((TaxVatModel selected) => selected.id == tax.id);
    notifyListeners();
  }

  /// Adds the taxes the helper suggests.
  void setAIProductVatTax(List<TaxVatModel>? taxes) {
    for (final TaxVatModel tax in taxes ?? const <TaxVatModel>[]) {
      if (!isSelected(tax)) _selectedTaxList.add(tax);
    }
    notifyListeners();
  }
}
