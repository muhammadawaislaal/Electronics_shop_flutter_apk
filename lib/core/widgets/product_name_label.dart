import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:groccery/features/home/presentation/providers/display_preferences_provider.dart';

/// Renders a product's English name, plus its Urdu name underneath when
/// the customer has turned on "Show Urdu Product Names" in Profile and the
/// product actually has one set (`nameUrdu`/`product['nameUrdu']`).
class ProductNameLabel extends StatelessWidget {
  final String name;
  final String? nameUrdu;
  final TextStyle nameStyle;
  final TextStyle? urduStyle;
  final int? maxLines;
  final TextOverflow? overflow;

  const ProductNameLabel({
    super.key,
    required this.name,
    required this.nameUrdu,
    required this.nameStyle,
    this.urduStyle,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final showUrdu = context.watch<DisplayPreferencesProvider>().showUrduNames;
    final hasUrdu = nameUrdu != null && nameUrdu!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: nameStyle, maxLines: maxLines, overflow: overflow),
        if (showUrdu && hasUrdu)
          Text(
            nameUrdu!,
            textDirection: TextDirection.rtl,
            style: urduStyle ?? nameStyle.copyWith(fontWeight: FontWeight.normal),
            maxLines: maxLines,
            overflow: overflow,
          ),
      ],
    );
  }
}
