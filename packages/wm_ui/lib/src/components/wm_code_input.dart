// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

/// 6-digit verification code input with label above and error message below.
class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    this.length = 6,
    this.label,
    this.errorText,
    required this.onChanged,
    this.onCompleted,
    this.initialValue = '',
  });

  final int length;
  final String? label;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final String initialValue;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode()..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTextChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final clamped =
        digits.length > widget.length ? digits.substring(0, widget.length) : digits;
    if (clamped != _controller.text) {
      _controller.value = TextEditingValue(
        text: clamped,
        selection: TextSelection.collapsed(offset: clamped.length),
      );
    }
    widget.onChanged(clamped);
    if (clamped.length == widget.length) {
      widget.onCompleted?.call(clamped);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final code = _controller.text;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: WmTypography.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: WmSpacing.sm),
        ],
        GestureDetector(
          onTap: () => _focusNode.requestFocus(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Hidden single TextField handles keyboard, paste, and autofill cleanly.
              Opacity(
                opacity: 0.0,
                child: SizedBox(
                  height: 54,
                  child: TextField(
                    key: const Key('wm_code_input_field'),
                    controller: _controller,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    onChanged: _handleTextChanged,
                  ),
                ),
              ),
              IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(widget.length, (index) {
                    final char = index < code.length ? code[index] : '';
                    final isCurrent =
                        _focusNode.hasFocus && index == code.length.clamp(0, widget.length - 1);
                    final borderColor = hasError
                        ? colors.error
                        : isCurrent
                            ? colors.primary
                            : char.isNotEmpty
                                ? colors.textPrimary
                                : colors.border;

                    return Expanded(
                      child: Container(
                        height: 54,
                        margin: EdgeInsets.only(
                          right: index < widget.length - 1 ? WmSpacing.sm : 0,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: WmRadius.inputBorder,
                          border: Border.all(
                            color: borderColor,
                            width: isCurrent || hasError ? 2 : 1.2,
                          ),
                        ),
                        child: Text(
                          char,
                          style: WmTypography.title.copyWith(
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: WmSpacing.sm),
          Text(
            widget.errorText!,
            style: WmTypography.caption.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}
