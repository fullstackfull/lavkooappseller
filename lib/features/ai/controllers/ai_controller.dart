import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_meta_seo_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_variation_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/genara_setup_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/image_response_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/pricing_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/title_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/title_suggestion_model.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/services/ai_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// What the helper answered: its suggestion, or why there is none.
class HelpersAnswer<T extends Object> {
  const HelpersAnswer.suggested(T this.suggestion) : why = null;
  const HelpersAnswer.none(String this.why) : suggestion = null;

  final T? suggestion;
  final String? why;
}

/// The helper that writes. It is asked and it suggests; nothing it says stands in a form before somebody has taken it.
class AiController extends ChangeNotifier {
  AiController({required this.aiServiceInterface});

  final AiServiceInterface aiServiceInterface;

  /// How often it may still be asked; nothing until the server has said it.
  int? _genLimit;
  int? get genLimit => _genLimit;

  final List<String> _keyWordList = <String>[];
  List<String> get keyWordList => _keyWordList;

  XFile? _pickedImage;
  XFile? get pickedImage => _pickedImage;

  /// The product was read from a picture: the chapters ask the helper by themselves when they are opened.
  bool _requestTypeImage = false;
  bool get requestTypeImage => _requestTypeImage;

  Future<HelpersAnswer<String>> generateTitle(
          {required String title, required String langCode}) =>
      _ask(aiServiceInterface.generateTitle(title: title, langCode: langCode),
          (Map<String, dynamic> answer) => TitleModel.fromJson(answer).data);

  Future<HelpersAnswer<String>> generateDescription(
          {required String title, required String langCode}) =>
      _ask(
          aiServiceInterface.generateDescription(
              title: title, langCode: langCode),
          (Map<String, dynamic> answer) => ProductHelper.htmlToPlainText(
              TitleModel.fromJson(answer).data ?? ''));

  Future<HelpersAnswer<GeneralSetupModel>> generateGeneralSetup(
          {required String title,
          required String description,
          required String langCode}) =>
      _ask(
          aiServiceInterface.generateGeneralData(
              title: title,
              description: description,
              langCode: langCode), (Map<String, dynamic> answer) {
        final GeneralSetupModel setup = GeneralSetupModel.fromJson(answer);
        return setup.data == null ? null : setup;
      });

  Future<HelpersAnswer<PricingModel>> generatePricing(
          {required String title, required String description}) =>
      _ask(
          aiServiceInterface.generatePricing(
              title: title,
              description: description), (Map<String, dynamic> answer) {
        final PricingModel pricing = PricingModel.fromJson(answer);
        return pricing.data == null ? null : pricing;
      });

  Future<HelpersAnswer<AiVariationModel>> generateVariationSetup(
          {required String title, required String description}) =>
      _ask(
          aiServiceInterface.generateVariationData(
              title: title,
              description: description), (Map<String, dynamic> answer) {
        final AiVariationModel kinds = AiVariationModel.fromJson(answer);
        return kinds.data == null ? null : kinds;
      });

  Future<HelpersAnswer<AiMetaSEOModel>> generateMetaSeoSetup(
          {required String title, required String description}) =>
      _ask(
          aiServiceInterface.generateMetaSeoData(
              title: title,
              description: description), (Map<String, dynamic> answer) {
        final AiMetaSEOModel search = AiMetaSEOModel.fromJson(answer);
        return search.data == null ? null : search;
      });

  /// Names made of [keyWordList].
  Future<HelpersAnswer<List<String>>> generateTitleSuggestions() => _ask(
          aiServiceInterface.generateTitleSuggestions(
              keywords: _keyWordList.join(', ')),
          (Map<String, dynamic> answer) {
        final List<String>? names =
            TitleSuggestionModel.fromJson(answer).data?.titles;
        return names?.isEmpty ?? true ? null : names;
      });

  /// The name of what stands on [pickedImage].
  Future<HelpersAnswer<String>> generateFromImage() async => _ask(
      aiServiceInterface.generateFromImage(
          image: await _madeSmall(File(_pickedImage!.path))),
      (Map<String, dynamic> answer) =>
          ImageResponseModel.fromJson(answer).data);

  Future<HelpersAnswer<T>> _ask<T extends Object>(Future<dynamic> request,
      T? Function(Map<String, dynamic> answer) read) async {
    final ApiResponse answer = await request;
    unawaited(generateLimitCheck());

    final T? suggestion =
        answer.response?.statusCode == 200 ? read(answer.response!.data) : null;
    if (suggestion != null && suggestion != '') {
      return HelpersAnswer<T>.suggested(suggestion);
    }

    return HelpersAnswer<T>.none(answer.response?.statusCode == 200
        ? getTranslated('the_helper_had_no_suggestion', Get.context!)!
        : ApiChecker.reasonOf(answer));
  }

  Future<void> generateLimitCheck() async {
    final ApiResponse answer = await aiServiceInterface.generateLimitCheck();
    final Object? body = answer.response?.data;
    if (body is Map<String, dynamic> && body['data'] is int) {
      _genLimit = body['data'];
      notifyListeners();
    }
  }

  void setKeyWord(String name) {
    if (!_keyWordList.contains(name)) _keyWordList.add(name);
    notifyListeners();
  }

  void removeKeyWord(int index) {
    _keyWordList.removeAt(index);
    notifyListeners();
  }

  void initializeKeyWords() => _keyWordList.clear();

  Future<void> pickImage() async {
    final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: AppConstants.imageQuality,
        maxHeight: AppConstants.imageGreatestSide,
        maxWidth: AppConstants.imageGreatestSide);
    if (picked == null) return;

    _pickedImage = picked;
    notifyListeners();
  }

  void removeImage() => _pickedImage = null;

  void setRequestType(bool isFromAPicture) {
    _requestTypeImage = isFromAPicture;
  }

  /// The helper only has to see what it is: the picture goes to it small.
  static Future<XFile> _madeSmall(File picture) async {
    final String small = path.join(Directory.systemTemp.path,
        'for-the-helper-${DateTime.now().millisecondsSinceEpoch}.jpeg');

    return await FlutterImageCompress.compressAndGetFile(picture.path, small,
            quality: 10, minHeight: 800, minWidth: 800) ??
        XFile(picture.path);
  }
}
