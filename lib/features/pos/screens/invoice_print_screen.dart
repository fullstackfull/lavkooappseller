import 'dart:async';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/light_theme.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/invoice_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';


class InVoicePrintScreen extends StatefulWidget {
  final InvoiceModel? invoice;
  final ShopModel? shopModel;
  final int? orderId;
  final double? discountProduct;
  final double? couponDiscountProduct;
  final double? extraDiscountAmount;
  final double? tax;
  final double? total;
  final double? subTotal;
  const InVoicePrintScreen({super.key, this.invoice, this.shopModel, this.orderId, this.discountProduct, this.total, this.couponDiscountProduct, this.tax, this.extraDiscountAmount, this.subTotal});

  @override
  State<InVoicePrintScreen> createState() => _InVoicePrintScreenState();
}

class _InVoicePrintScreenState extends State<InVoicePrintScreen> {
  final splashProvider = Provider.of<SplashController>(Get.context!, listen: false);

  bool connected = false;
  List<BluetoothInfo>? availableBluetoothDevices;
  bool _isLoading = false;
  final List<int> _paperSizeList = [80, 58];
  int _selectedSize = 80;
  ScreenshotController screenshotController = ScreenshotController();
  String? _warningMessage;
  bool _printLoading = false;

  Future<void> getBluetooth() async {
    setState(() {
      _isLoading = true;
    });

    final List<BluetoothInfo> bluetoothDevices = await PrintBluetoothThermal.pairedBluetooths;
    if (kDebugMode) {
      print("Bluetooth list: $bluetoothDevices");
    }
    connected = await PrintBluetoothThermal.connectionStatus;

    if(!connected) {
      _warningMessage = null;
      Provider.of<CartController>(Get.context!, listen: false).setBluetoothMacAddress('');
    } else {
      _warningMessage =  getTranslated('please_enable_your_location_and_bluetooth_in_your_system',  Get.context!)!;
    }

    setState(() {
      availableBluetoothDevices = bluetoothDevices;
      _isLoading = false;
    });
  }

  Future<void> setConnect(String mac) async {
    final bool result = await PrintBluetoothThermal.connect(macPrinterAddress: mac);

    if (result) {
      setState(() {
        connected = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    getBluetooth();
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// method to scan devices according PrinterType
  Future _printReceipt(Uint8List screenshot) async {
    bool connectionStatus = await PrintBluetoothThermal.connectionStatus;
    if (connectionStatus) {
      List<int> ticket = await testTicket(screenshot);
      final result = await PrintBluetoothThermal.writeBytes(ticket);
      if (kDebugMode) {
        print("print result: $result");
      }
    } else {
      showCustomSnackBarWidget(getTranslated('no_thermal_printer_connected',  Get.context!,)!, Get.context!, sanckBarType: SnackBarType.warning);
    }
    setState(() {
      _printLoading = false;
    });
  }

  Future<List<int>> testTicket(Uint8List screenshot) async {
    List<int> bytes = [];
    final img.Image? image = img.decodeImage(screenshot);
    img.Image resized = img.copyResize(image!, width: _selectedSize == 80 ? 500 : 365);
    final profile = await CapabilityProfile.load();
    final generator = Generator(_selectedSize == 80 ? PaperSize.mm80 : PaperSize.mm58, profile);

    // Using `ESC *`
    bytes += generator.image(resized);

    bytes += generator.feed(2);
    bytes += generator.cut();
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<BluetoothInfo> printers = availableBluetoothDevices ?? <BluetoothInfo>[];

    return Column(
      children: [
        LavkooSheetHeadWidget(title: getTranslated('print_invoice', context)!),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LavkooGroupWidget(
                title: getTranslated('paired_bluetooth', context)!,
                trailing: LavkooIconButtonWidget(
                  icon: Icons.refresh_rounded,
                  label: getTranslated('retry', context)!,
                  isBusy: _isLoading,
                  onTap: getBluetooth,
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final BluetoothInfo printer in printers) Consumer<CartController>(
                    builder: (context, cartController, child) {
                      final bool isChosen = printer.macAdress == cartController.getBluetoothMacAddress();
                      final bool isConnected = connected && isChosen;

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        selected: isConnected,
                        leading: Icon(Icons.print_outlined, color: palette.primary),
                        onTap: () {
                          if(printer.macAdress.isNotEmpty) {
                            if(!connected) {
                              cartController.setBluetoothMacAddress(printer.macAdress);
                            }
                            setConnect(printer.macAdress);
                          }
                        },
                        title: Text(printer.name, style: robotoMedium.copyWith(fontSize: 15, color: palette.text)),
                        subtitle: Text(getTranslated(isConnected ? 'connected' : 'click_to_connect', context)!,
                          style: robotoRegular.copyWith(fontSize: 13, color: isConnected ? palette.success : palette.mutedText),
                        ),
                        trailing: isChosen ? Icon(Icons.check_circle_rounded, color: palette.success) : null,
                      );
                    },
                  ),
                  if (printers.isEmpty && !_isLoading) Text(
                    _warningMessage ?? getTranslated('no_thermal_printer_connected', context)!,
                    style: robotoRegular.copyWith(fontSize: 14, color: _warningMessage == null ? palette.mutedText : palette.error),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(getTranslated('select', context)!, style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText)),
                    for (final int size in _paperSizeList) ChoiceChip(
                      label: Text('$size''mm'),
                      selected: _selectedSize == size,
                      onSelected: (_) => setState(() => _selectedSize = size),
                    ),
                  ]),
                ]),
              ),

              // What the printer gets is a picture of this: ink on white paper, whatever the look of the app.
              Theme(
                data: light,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.black),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(LavkooShape.inner),
                    child: ColoredBox(color: Colors.white, child: InvoiceDialogWidget(
                shopModel: widget.shopModel, orderId: widget.orderId, invoice: widget.invoice,
                discountProduct: widget.discountProduct, total: widget.total, couponDiscountProduct: widget.couponDiscountProduct,
                extraDiscountAmount: widget.extraDiscountAmount,
                tax: widget.tax, screenshotController: screenshotController,
                subTotal: widget.subTotal,
              )),
                  ),
                ),
              ),
            ]),
          ),
        ),

        DecoratedBox(
          decoration: LavkooShape.bar(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: CustomButtonWidget(
              btnTxt: _printLoading ? getTranslated('printing',  Get.context!)! : getTranslated('print_invoice',  Get.context!)!,
              onTap : _printLoading ? null : () {
                setState(() {
                  _printLoading = true;
                });
                screenshotController.capture(delay: const Duration(milliseconds: 10)).then((Uint8List? capturedImage) {
                  //Capture Done
                  if (kDebugMode) {
                    print('its calling :  $capturedImage');
                  }
                  _printReceipt(capturedImage!);
  
                }).catchError((onError) {
                  if (kDebugMode) {
                    print(onError);
                  }
                });
              },
            ),
          ),
        ),
      ],
    );
  }
}
