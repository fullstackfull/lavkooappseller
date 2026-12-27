import 'package:syriacosmeticsmanger/helper/number_of.dart';
class BusinessModel {
  int? _id;
  String? _title;
  String? _duration;
  double? _cost;

  BusinessModel(
      {int? id, String? title, String? duration, double? cost}) {
    _id = id;
    _title = title;
    _duration = duration;
    _cost = cost;
  }

  int? get id => _id;
  String? get title => _title;
  String? get duration => _duration;
  double? get cost => _cost;

  BusinessModel.fromJson(Map<String, dynamic> json) {
    _id = json['id'];
    _title = json['title'];
    _duration = json['duration'];
    _cost = doubleOf(json['cost']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['title'] = _title;
    data['duration'] = _duration;
    data['cost'] = _cost;
    return data;
  }
}
