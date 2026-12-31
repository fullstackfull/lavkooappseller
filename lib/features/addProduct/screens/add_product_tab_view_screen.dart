import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/one_like_another_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_row_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapters.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_so_far_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/genertate_count_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_invitation_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The bench a product is made on: over it the product as customers will see it, under it the five chapters of its form,
/// each with what stands in it. A chapter can be left and come back to; the product is sent from here.
class AddProductTabView extends StatefulWidget {
  const AddProductTabView({super.key, this.product, this.fromHome = false})
      : _isCopy = false;

  /// A new product that begins with what stands in [product].
  const AddProductTabView.oneLike(Product this.product, {super.key})
      : fromHome = false,
        _isCopy = true;

  /// The product that is edited, or nothing for a new one.
  final Product? product;
  final bool _isCopy;
  final bool fromHome;

  @override
  State<AddProductTabView> createState() => _AddProductTabViewState();
}

class _AddProductTabViewState extends State<AddProductTabView> {
  late final ProductDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = ProductDraft.of(context,
        original: widget.product, isCopy: widget._isCopy);
    _draft.load(context);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _open(ProductChapter chapter) {
    final Widget page = chapter.page(_draft);
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  /// To the first chapter that is not done; once all are, to the shop.
  void _goOn() {
    final ProductChapter? undone = _draft.firstUndone;
    if (undone == null) {
      _draft.send(context);
    } else {
      if (!_draft.isNew) _draft.tries(undone);
      _open(undone);
    }
  }

  String _wayOn(BuildContext context) {
    if (!_draft.isNew) return getTranslated('save_changes', context)!;
    final ProductChapter? undone = _draft.firstUndone;

    return undone == null
        ? getTranslated('save_the_product', context)!
        : '${getTranslated('next', context)}: ${undone.titleIn(context, _draft)}';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _draft,
        builder: (BuildContext context, _) => AskBeforeLeavingWidget(
          isChanged: _draft.isSending || _draft.isChanged,
          child: Scaffold(
            appBar: CustomAppBarWidget(
              title: getTranslated(
                  _draft.isNew ? 'add_product' : 'update_product', context),
              centerTitle: false,
              isAction: true,
              isFilter: true,
              widget: const GeneratesLeftCount(),
              onBackPressed: () => Navigator.of(context).maybePop(),
            ),
            body: _draft.isReading || _draft.whyNotRead != null
                ? LavkooUnreadWidget(
                    why: _draft.whyNotRead,
                    again: () => _draft.load(context),
                    waiting: const SingleChildScrollView(
                      child: Column(children: <Widget>[
                        LavkooBonesWidget(
                            of: LavkooBones.stage, height: 236, count: 1),
                        LavkooBonesWidget(of: LavkooBones.row, count: 5),
                      ]),
                    ),
                  )
                : _bench(context),
          ),
        ),
      );

  Widget _bench(BuildContext context) => Column(children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 6, bottom: 24),
            children: <Widget>[
              ProductSoFarWidget(
                  draft: _draft,
                  onPictures: () => _open(ProductChapter.pictures)),
              if (_draft.isBlank) ...<Widget>[
                HelperInvitationWidget(draft: _draft),
                if (!_draft.isChanged) const OneLikeAnotherWidget(),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 16, 0),
                child: Column(children: <Widget>[
                  for (final ProductChapter chapter in ProductChapter.values)
                    ProductChapterRowWidget(
                      draft: _draft,
                      chapter: chapter,
                      onOpen: () => _open(chapter),
                    ),
                ]),
              ),
            ],
          ),
        ),
        LavkooBottomBarWidget(
          above:
              _draft.isSending && _draft.toSend > 0 ? _onItsWay(context) : null,
          children: <Widget>[
            LavkooBusyButtonWidget(
              text: _wayOn(context),
              isBusy: _draft.isSending,
              onPressed: _goOn,
            ),
          ],
        ),
      ]);

  Widget _onItsWay(BuildContext context) => Semantics(
        liveRegion: true,
        child: Text(
          '${getTranslated('files_sent', context)}: ${_draft.sent} / ${_draft.toSend}',
          textAlign: TextAlign.center,
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).secondText),
        ),
      );
}
