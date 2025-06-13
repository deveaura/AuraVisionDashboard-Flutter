import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/theme/app_input_decoration.dart';
import '../../../core/theme/app_styles.dart';

enum LabelMode { labelText, hintText }

class CustomTextFormField extends StatefulWidget {
  final String label;
  final String? name;
  final bool obscureText;
  final LabelMode labelMode;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? prefixIcon;
  final Widget? suffixIcon;
  final Color? prefixIconColor;
  final TextInputType? keyboardType;
  final InputDecoration? inputDecoration;
  final String? Function(String? value)? validator;
  final void Function()? onTap;
  final void Function(PointerDownEvent event)? onTapOutside;
  final void Function(String? value)? onSubmitted;
  final void Function(String? value)? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final bool enabled, readOnly;
  final String? initialValue;
  final Iterable<String>? autofillHints;
  const CustomTextFormField({
    super.key,
    required this.label,
    this.name,
    this.labelMode = LabelMode.hintText,
    this.controller,
    this.focusNode,
    this.obscureText = false,
    this.prefixIcon,
    this.prefixIconColor,
    this.inputDecoration,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.onTap,
    this.onTapOutside,
    this.onSubmitted,
    this.onChanged,
    this.inputFormatters,
    this.textInputAction,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.initialValue,
    this.autofillHints,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _obscureText;

  _CustomTextFormFieldState() : _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: FormBuilderTextField(
        autofillHints: widget.autofillHints,
        initialValue: widget.initialValue,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        maxLines: widget.maxLines,
        name: (widget.name == null) ? widget.label : widget.name!,
        focusNode: widget.focusNode,
        controller: widget.controller,
        obscureText: (widget.obscureText) ? _obscureText : false,
        keyboardType: widget.keyboardType,
        style: AppStyles.f18w400.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        validator: widget.validator,
        inputFormatters: widget.inputFormatters,
        onTap: widget.onTap,
        onTapOutside: widget.onTapOutside,
        onSubmitted: widget.onSubmitted,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        magnifierConfiguration: TextMagnifierConfiguration.disabled,
        decoration:
            widget.inputDecoration ??
            AppInputDecoration(context).copyWith(
              hintText:
                  (widget.labelMode == LabelMode.hintText)
                      ? widget.label.tr()
                      : null,
              labelText:
                  (widget.labelMode == LabelMode.labelText)
                      ? widget.label.tr()
                      : null,
              prefixIconConstraints: BoxConstraints.loose(Size(50.sp, 25.sp)),
              prefixIcon:
                  (widget.prefixIcon == null)
                      ? null
                      : Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 24.sp,
                          end: 5.sp,
                        ),
                        child: SvgPicture.asset(
                          widget.prefixIcon!,
                          height: 20.sp,
                          width: 20.sp,
                          colorFilter: ColorFilter.mode(
                            widget.prefixIconColor ??
                                Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
              suffixIcon:
                  (widget.obscureText)
                      ? Padding(
                        padding: EdgeInsetsDirectional.only(end: 12.sp),
                        child: IconButton(
                          onPressed:
                              () => setState(() {
                                _obscureText = !_obscureText;
                              }),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            (_obscureText)
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 25.sp,
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      )
                      : (widget.suffixIcon != null)
                      ? widget.suffixIcon
                      : null,
            ),
      ),
    );
  }
}
