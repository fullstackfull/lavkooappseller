import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/chat_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ChatCardWidget extends StatelessWidget {
  final Chat? chat;
  final Function callBack;
  const ChatCardWidget({super.key, this.chat, required this.callBack});

  @override
  Widget build(BuildContext context) {

    int? id = Provider.of<ChatController>(context, listen: false).userTypeIndex == 0 ?
    chat!.customer?.id?? -1 : chat!.deliveryManId;

    String? image = Provider.of<ChatController>(context, listen: false).userTypeIndex == 0 ?
    chat!.customer != null? chat?.customer?.imageFullUrl?.path: '' : chat!.deliveryMan?.imageFullUrl?.path;

    String name = Provider.of<ChatController>(context, listen: false).userTypeIndex == 0 ?
    chat!.customer != null?
    '${chat!.customer?.fName} ${chat!.customer?.lName}' :'Deleted' :
    '${chat!.deliveryMan?.fName??'Deliveryman'} ${chat!.deliveryMan?.lName??'Deleted'}';

    final bool isDeleted = name.trim() == "Deleted";
    final bool isSeen = chat?.seenBySeller ?? false;
    final int unread = chat?.unseenMessageCount ?? 0;
    final LavkooPalette palette = LavkooPalette.of(context);
    final String deleted = getTranslated('deleted_account', context)!;
    final String shownName = isDeleted ? deleted : name.replaceAll('Deliveryman Deleted', deleted).replaceAll(' Deleted', '');

    return InkWell(
      onTap: () {
        if (chat == null) return;

        Provider.of<ChatController>(context, listen: false).seenMessage( context, id, id);
        callBack();

        if(isDeleted){
          showCustomSnackBarWidget(getTranslated('customer_was_deleted', context), context,  sanckBarType: SnackBarType.warning);
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) {
            return ChatScreen(userId: id, name: shownName, chat: chat!);
          }));
        }
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
        child: Row(children: [
          LavkooFaceWidget(name: shownName, address: image, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(shownName, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: (isSeen ? robotoMedium : robotoBold).copyWith(fontSize: 15.5, color: palette.text)),
                ),
                const SizedBox(width: 10),
                Text(DayNames.moment(context, chat!.createdAt),
                    style: (unread > 0 ? robotoMedium : robotoRegular)
                        .copyWith(fontSize: 12.5, color: unread > 0 ? palette.primary : palette.mutedText)),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                if (chat!.message == null && chat!.attachment != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 5),
                    child: Icon(Icons.attach_file_rounded, size: 16, color: palette.mutedText),
                  ),
                Expanded(
                  child: Text( (chat!.message == null && chat!.attachment != null) ? getTranslated('sent_attachment', context)! : chat!.message??'',
                    maxLines: 1,overflow: TextOverflow.ellipsis,
                    style: (isSeen ? robotoRegular : robotoMedium)
                        .copyWith(fontSize: 13.5, height: 1.5, color: isSeen ? palette.mutedText : palette.text),
                  ),
                ),
                if (unread > 0)
                  Container(
                    margin: const EdgeInsetsDirectional.only(start: 10),
                    constraints: const BoxConstraints(minWidth: 24),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: ShapeDecoration(color: palette.primary, shape: const StadiumBorder()),
                    child: Text('$unread', textAlign: TextAlign.center,
                        style: robotoBold.copyWith(fontSize: 12.5, color: palette.onPrimary)),
                  ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
