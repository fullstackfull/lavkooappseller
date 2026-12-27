

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';

class CustomerSearchScreen extends StatefulWidget {
  final bool isCoupon;
  final bool fromOrderFilter;
  const CustomerSearchScreen({super.key, this.isCoupon = false, this.fromOrderFilter = false});

  @override
  State<CustomerSearchScreen> createState() => _CustomerSearchScreenState();
}

class _CustomerSearchScreenState extends State<CustomerSearchScreen> {

  @override
  void initState() {
    if(!widget.isCoupon) {
      Provider.of<CustomerController>(context, listen: false).getCustomerList('all');
    }
    super.initState();
  }

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('search_customer', context)),
      body: Column(children: [
        Consumer2<CustomerController, CouponController>(
          builder: (context, customerProvider, couponProvider, _) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: CustomSearchFieldWidget(
                        controller: searchController,
                        hint: getTranslated('search', context),
                        prefix: Images.iconsSearch,
                        iconPressed: () => (){},
                        onSubmit: (text) => (){},
                        onChanged: (value){
                          if(value.toString().isNotEmpty){
                            if(widget.isCoupon) {
                              couponProvider.getCouponCustomerList(context,value);
                            } else {
                              customerProvider.searchCustomer(context,value);
                            }
                          }else if (value.toString().isEmpty && !widget.isCoupon) {
                            customerProvider.searchCustomer(context,'');
                          }
                        },
            ),
          ),
        ),

        Expanded(
          child: Consumer<CouponController>(
            builder: (context, couponProvider, _) {
              return Consumer<CustomerController>(
                  builder: (context, customerProvider, child) {
                    List<Customers>? customerList = [];
                    if(widget.fromOrderFilter){
                      customerList.add(
                        Customers(
                          id: -1,
                          fName: getTranslated('all_customer', context),
                          lName: '',
                          phone:  null,
                          image: null,
                          email: null,
                          walletBalance: null
                        )
                      );
                    }
                    if(widget.isCoupon) {
                      customerList.addAll(couponProvider.couponCustomerList ?? []);
                    } else {
                      customerList.addAll(customerProvider.searchedCustomerList ?? []);
                    }
                    return customerList.isNotEmpty ?
                    ListView.builder(
                        itemCount: customerList.length,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemBuilder: (ctx,index){
                          final Customers customer = customerList[index];
                          final String name = widget.isCoupon && customer.id == 0
                              ? getTranslated('all_customer', context)!
                              : '${customer.fName} ${customer.lName}';

                          return LavkooCardWidget(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            corner: LavkooShape.inner,
                            onTap: () {
                              if(widget.isCoupon) {
                                couponProvider.setCustomerInfo(customerList[index].id,
                                    '${customerList[index].fName} ${customerList[index].lName}', true);
                                couponProvider.searchCustomerController.text = '${customerList[index].fName??''} ${customerList[index].lName??''}';
                                Provider.of<CouponController>(context, listen: false).setCouponCustomerIndex(index, customerList[index].id ?? 0, true);
                              } else if (widget.fromOrderFilter) {
                                Provider.of<OrderController>(context, listen: false).askForOrdersOf(customer.id!, '${customer.fName ?? ''} ${customer.lName ?? ''}'.trim());
                              } else {
                                customerProvider.setCustomerInfo(customerList[index].id, '${customerList[index].fName} ${customerList[index].lName}',
                                  customer.phone, true, customer.walletBalance,
                                );
                                Provider.of<CartController>(context, listen: false).searchCustomerController.text = '${customerList[index].fName} ${customerList[index].lName}';
                              }
                              Navigator.pop(context);
                            },
                            child: Row(children: [
                              Icon(customer.id == -1 ? Icons.groups_outlined : Icons.person_outline_rounded, color: palette.primary),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(name, style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
                                if((customer.phone ?? '').isNotEmpty) Text(customer.phone!,
                                  textDirection: TextDirection.ltr,
                                  style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText),
                                ),
                              ])),
                            ]),
                          );
                        }) : const NoDataScreen();
                  }
              );
            }
          ),
        )

      ],)
    );
  }
}
