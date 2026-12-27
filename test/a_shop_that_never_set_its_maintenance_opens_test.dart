import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

/// The server writes what was never set as an empty list, and the app stayed on its first page for ever over it.
void main() {
  test('an empty list in the place of the maintenance settings is no setting',
      () {
    final MaintenanceMode mode = MaintenanceMode.fromJson(<String, dynamic>{
      'maintenance_status': 0,
      'selected_maintenance_system': <dynamic>[],
      'maintenance_messages': <dynamic>[],
      'maintenance_type_and_duration': <dynamic>[],
    });

    expect(mode.maintenanceStatus, 0);
    expect(mode.selectedMaintenanceSystem, isNull);
    expect(mode.maintenanceMessages, isNull);
    expect(mode.maintenanceTypeAndDuration, isNull);
  });

  test('what was set is read as before', () {
    final MaintenanceMode mode = MaintenanceMode.fromJson(<String, dynamic>{
      'maintenance_status': 1,
      'selected_maintenance_system': <String, dynamic>{'vendor_app': 1},
      'maintenance_messages': <String, dynamic>{
        'business_number': 1,
        'business_email': 0,
        'maintenance_message': 'Back soon',
        'message_body': 'At noon'
      },
      'maintenance_type_and_duration': <String, dynamic>{
        'maintenance_duration': 'until_change'
      },
    });

    expect(mode.selectedMaintenanceSystem?.vendorApp, 1);
    expect(mode.maintenanceMessages?.maintenanceMessage, 'Back soon');
    expect(
        mode.maintenanceTypeAndDuration?.maintenanceDuration, 'until_change');
  });
}
