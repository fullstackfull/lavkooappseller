import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// ONE market's operational log, and the writing of a note on it (GCC-20 level 2, L2-4).
///
/// **A note changes nothing anybody acts on.** The screen says so in as many words,
/// because an operator reading "write a note" on a platform console could reasonably
/// wonder whether it reaches the market's shop front. It does not: no figure, no
/// gate, no notification, and the storefront cannot see it.
///
/// The log is append-only, so there is no edit and no delete here -- there is none in
/// the API either.
class PlatformAdminMarketNotesScreen extends StatefulWidget {
  const PlatformAdminMarketNotesScreen({super.key});

  @override
  State<PlatformAdminMarketNotesScreen> createState() =>
      _PlatformAdminMarketNotesScreenState();
}

class _PlatformAdminMarketNotesScreenState
    extends State<PlatformAdminMarketNotesScreen> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller,
          Widget? child) {
        if (controller.marketNotesNeedOneMarket) {
          return Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Text(
              getTranslated(
                  'platform_admin_market_notes_choose_market', context)!,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
            ),
          );
        }

        final List<PlatformMarketNoteModel>? notes = controller.marketNotes;
        final PlatformAdminFailure? failure = controller.marketNotesFailure;

        return RefreshIndicator(
          onRefresh: () => controller.loadMarketNotes(force: true),
          child: ListView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            children: <Widget>[
              Text(
                getTranslated(
                    'platform_admin_market_notes_explainer', context)!,
                style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              if (controller.canWriteMarketNotes)
                ..._writer(context, controller),
              if (failure != null) ...<Widget>[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              if (notes == null)
                const SizedBox(height: 240, child: PlatformAdminLoader())
              else if (notes.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  child: Text(
                    getTranslated('platform_admin_no_market_notes', context)!,
                    textAlign: TextAlign.center,
                    style: robotoRegular.copyWith(
                        color: Theme.of(context).hintColor),
                  ),
                )
              else
                ...notes.map(
                    (PlatformMarketNoteModel note) => _tile(context, note)),
              if (controller.marketNotesHaveMore)
                Center(
                  child: controller.isLoadingMoreMarketNotes
                      ? const Padding(
                          padding:
                              EdgeInsets.all(Dimensions.paddingSizeDefault),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: controller.loadMoreMarketNotes,
                          child: Text(getTranslated(
                              'platform_admin_load_more', context)!),
                        ),
                ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _writer(
          BuildContext context, PlatformAdminController controller) =>
      <Widget>[
        TextField(
          controller: _note,
          maxLines: 3,
          maxLength: 2000,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: getTranslated('platform_admin_market_note', context),
            border: const OutlineInputBorder(),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: controller.isWritingMarketNote
              ? const Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton.icon(
                  onPressed: _note.text.trim().isEmpty
                      ? null
                      : () => _write(context, controller),
                  icon: const Icon(Icons.add_comment_outlined,
                      size: Dimensions.fontSizeDefault),
                  label: Text(getTranslated(
                      'platform_admin_write_market_note', context)!),
                ),
        ),
        if (controller.writeNoteFailure != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: controller.writeNoteFailure!),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ];

  Widget _tile(BuildContext context, PlatformMarketNoteModel note) => Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(
                color: Theme.of(context).hintColor.withValues(alpha: .2)),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(note.note,
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault)),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Text(
                  '#${note.writtenBy}'
                  '${note.writtenAt == null ? '' : ' · ${PlatformAdminTexts.moment(note.writtenAt!)}'}',
                  style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).hintColor),
                ),
              ]),
        ),
      );

  Future<void> _write(
      BuildContext context, PlatformAdminController controller) async {
    final PlatformAdminFailure? failure =
        await controller.writeMarketNote(note: _note.text.trim());

    if (!context.mounted || failure != null) return;

    _note.clear();
    setState(() {});
  }
}
