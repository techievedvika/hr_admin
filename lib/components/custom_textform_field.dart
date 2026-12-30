import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'color_const.dart';

class CustomTextFormField extends StatefulWidget {
  final TextEditingController? textController;
  final IconData? prefixIcon;
  final String? hintText;
  final String? labelText;
  final IconButton? suffixIcon;
  final bool? obscureText;
  final bool? readOnly;
  final TextInputType? textInputType;
  final int? maxlines;
  final TextAlign textAlign;
  final bool showCharacterCount;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final String? Function(String?)? onSaved;
  final Function()? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final BorderRadius? borderRadius;

  final Color? accentColor;

  const CustomTextFormField({
    super.key,
    this.textController,
    this.prefixIcon,
    this.hintText,
    this.labelText,
    this.suffixIcon,
    this.obscureText,
    this.textInputType,
    this.maxlines,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.onSaved,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.onChanged,
    this.showCharacterCount = false,
    this.textCapitalization = TextCapitalization.none,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.accentColor,
  });

  @override
  _CustomTextFormFieldState createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  int _characterCount = 0;

  /// 🔥 THE REAL FIX
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _focusNode = FocusNode();

    /// Prevent TextFormField from regaining focus after rebuild
    _focusNode.canRequestFocus = !(widget.readOnly ?? false);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          focusNode: _focusNode,        // 🔥 prevents auto-refocus
          onTap: widget.onTap ?? () {},
          controller: widget.textController!,
          obscureText: widget.obscureText ?? false,
          readOnly: widget.readOnly ?? false,
          keyboardType: widget.textInputType,
          maxLines: widget.maxlines ?? 1,
          textAlign: widget.textAlign,

          onChanged: (value) {
            setState(() => _characterCount = value.length);
            widget.onChanged?.call(value);
          },

          validator: widget.validator,
          onSaved: widget.onSaved,
          inputFormatters: widget.inputFormatters,
          textCapitalization: widget.textCapitalization,

          decoration: InputDecoration(
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, color: accent)
                : null,
            suffixIcon: widget.suffixIcon,
            label: widget.labelText != null
                ? Text(
              widget.labelText!,
              style: AppStyles.captionText(
                context,
                AppColors.outline,
                12,
              ),
            )
                : null,
            hintText: widget.hintText ?? '',
            floatingLabelStyle: TextStyle(color: accent),

            errorStyle: const TextStyle(
              height: 1.5,
              color: AppColors.error,
              fontSize: 12,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius!,
              borderSide: BorderSide(
                width: 1,
                color: accent.withOpacity(0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius!,
              borderSide: BorderSide(width: 2, color: accent),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius!,
              borderSide: const BorderSide(width: 1, color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius!,
              borderSide: const BorderSide(width: 2, color: AppColors.error),
            ),
          ),
        ),

        if (widget.showCharacterCount)
          Padding(
            padding: const EdgeInsets.only(top: 5, right: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$_characterCount characters',
                  style: const TextStyle(
                    color: AppColors.outline,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
