import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/models/notification_model.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/services/notification_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

class NotificationController with ChangeNotifier, TellsWhatWasNotRead {

  final NotificationServiceInterface notificationServiceInterface ;
  NotificationController({required this.notificationServiceInterface});


  NotificationItemModel? notificationModel;


  Future<void> getNotificationList(int offset) async{
    readsAgain();
    ApiResponse apiResponse = await notificationServiceInterface.getNotificationList(offset);
    if(apiResponse.response?.statusCode == 200) {
      if(offset == 1){
        notificationModel = NotificationItemModel.fromJson(apiResponse.response?.data);
      }else{
        notificationModel?.notification?.addAll(NotificationItemModel.fromJson(apiResponse.response?.data).notification!);
        notificationModel?.offset = NotificationItemModel.fromJson(apiResponse.response?.data).offset;
        notificationModel?.totalSize = NotificationItemModel.fromJson(apiResponse.response?.data).totalSize;
      }
    }else{
      wasNotRead(apiResponse);
    }
    notifyListeners();
  }

  void clearNotifications() {
    notificationModel = null;
    notifyListeners();
  }

  /// The notice is marked where it stands: reading the list again would throw away every page after the
  /// first and lose the place of the reader.
  Future<void> seenNotification(int id) async{
    ResponseModel responseModel = await notificationServiceInterface.seenNotification(id);
    if(!responseModel.isSuccess) return;

    for (final NotificationItem notice in notificationModel?.notification ?? <NotificationItem>[]) {
      if (notice.id != id || notice.notificationSeenStatus == 1) continue;
      notice.notificationSeenStatus = 1;
      notificationModel?.newNotificationItem = math.max(0, (notificationModel?.newNotificationItem ?? 1) - 1);
    }
    notifyListeners();
  }
}