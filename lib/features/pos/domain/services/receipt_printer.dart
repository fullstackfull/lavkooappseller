import 'dart:typed_data';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// How wide the roll of a thermal printer is, and how many dots of it a receipt fills.
enum ReceiptPaper {
  wide(80, 500, PaperSize.mm80),
  narrow(58, 365, PaperSize.mm58);

  const ReceiptPaper(this.millimetres, this.dots, this.size);

  /// How many dots of the printer one point of the screen becomes, so that a letter is as large on either roll.
  static const double dotsToThePoint = 5 / 3;

  final int millimetres;
  final int dots;
  final PaperSize size;

  double get widthOnTheScreen => dots / dotsToThePoint;
}

/// The thermal printers this device is paired with, and the way the picture of a receipt gets onto their paper.
class ReceiptPrinter {
  const ReceiptPrinter();

  /// Asks for what the device needs to find a printer, one after the other, and stops at the first refusal.
  Future<bool> askForLeave() async {
    for (final Permission permission in <Permission>[
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ]) {
      if ((await permission.request()).isDenied) return false;
    }
    return true;
  }

  Future<List<BluetoothInfo>> get paired =>
      PrintBluetoothThermal.pairedBluetooths;

  Future<bool> get isConnected => PrintBluetoothThermal.connectionStatus;

  Future<bool> connect(String address) async {
    if (await isConnected) await PrintBluetoothThermal.disconnect;
    return PrintBluetoothThermal.connect(macPrinterAddress: address);
  }

  Future<bool> print(Uint8List picture, ReceiptPaper paper) async =>
      PrintBluetoothThermal.writeBytes(await _ticketOf(picture, paper));

  Future<List<int>> _ticketOf(Uint8List picture, ReceiptPaper paper) async {
    final img.Image receipt =
        img.copyResize(img.decodeImage(picture)!, width: paper.dots);
    final Generator generator =
        Generator(paper.size, await CapabilityProfile.load());

    return <int>[
      ...generator.image(receipt),
      ...generator.feed(2),
      ...generator.cut(),
    ];
  }
}
