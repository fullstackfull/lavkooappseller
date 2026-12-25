import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Has a sheet rise over the page, as tall as it needs and clear of the keyboard and the top of the
/// screen. Returns what the sheet was closed with.
Future<T?> showLavkooSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: LavkooPalette.of(context).surface,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(LavkooShape.card))),
      builder: builder,
    );
