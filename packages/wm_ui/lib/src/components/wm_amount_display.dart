import 'package:flutter/material.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_typography.dart';

class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.formattedAmount,
    this.isHidden = false,
    this.style,
    this.color,
    this.semanticLabel,
  });

  final String formattedAmount;
  final bool isHidden;
  final TextStyle? style;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final effectiveStyle = (style ?? WmTypography.display).copyWith(
      color: color ?? colors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final displayText = isHidden ? 'USD ••••••' : formattedAmount;
    final semantics =
        semanticLabel ?? (isHidden ? 'Balance hidden' : formattedAmount);

    return Semantics(
      label: semantics,
      child: Text(
        displayText,
        style: effectiveStyle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
