import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    this.decoration = const InputDecoration(),
    super.key,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled,
    this.maxLength,
    this.maxLines = 1,
    this.textDirection,
    this.password = false,
    this.obscureText = false,
    this.focusNode,
    this.textAlign = TextAlign.start,
    this.style,
    this.onTap,
    this.readOnly = false,
    this.initialValue,
    this.autovalidateMode = AutovalidateMode.onUnfocus,
  });

  final TextEditingController? controller;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool enableSuggestions;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool? enabled;
  final int? maxLength;
  final int? maxLines;
  final TextDirection? textDirection;
  final bool password;
  final bool obscureText;
  final FocusNode? focusNode;
  final TextAlign textAlign;
  final TextStyle? style;
  final VoidCallback? onTap;
  final bool readOnly;
  final String? initialValue;
  final AutovalidateMode autovalidateMode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final decoration = widget.password
        ? widget.decoration.copyWith(
            suffixIcon: IconButton(
              tooltip: _visible
                  ? context.l10n.hidePassword
                  : context.l10n.showPassword,
              onPressed: widget.enabled == false
                  ? null
                  : () => setState(() => _visible = !_visible),
              icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
            ),
          )
        : widget.decoration;
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      decoration: decoration,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      autocorrect: !widget.password && widget.autocorrect,
      enableSuggestions: !widget.password && widget.enableSuggestions,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      enabled: widget.enabled,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      textDirection: widget.textDirection,
      obscureText: widget.obscureText || (widget.password && !_visible),
      focusNode: widget.focusNode,
      textAlign: widget.textAlign,
      style: widget.style,
      onTap: widget.onTap,
      readOnly: widget.readOnly,
    );
  }
}

class AppOtpInput extends StatelessWidget {
  const AppOtpInput({
    required this.controller,
    super.key,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    enabled: enabled,
    decoration: InputDecoration(
      labelText: context.l10n.otpLabel,
      counterText: '',
    ),
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    autocorrect: false,
    enableSuggestions: false,
    textDirection: TextDirection.ltr,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    maxLength: 6,
    onFieldSubmitted: onSubmitted,
  );
}

class AppPageHeader extends StatelessWidget {
  const AppPageHeader(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      if (subtitle case final text?) Text(text),
    ],
  );
}

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(semanticsLabel: label),
  );
}

class AppFileUpload extends StatelessWidget {
  const AppFileUpload({
    required this.label,
    required this.onPick,
    super.key,
    this.name,
    this.progress,
    this.onRemove,
  });
  final String label;
  final String? name;
  final double? progress;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppPageHeader(label, subtitle: context.l10n.clinicalFileRules),
      if (name case final value?) Text(value),
      if (progress case final value?)
        LinearProgressIndicator(value: value < 0 ? null : value),
      Wrap(
        spacing: DesignTokens.spacing['2']!,
        children: [
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.attach_file),
            label: Text(
              name == null
                  ? context.l10n.chooseClinicalFile
                  : context.l10n.replaceCredential,
            ),
          ),
          if (onRemove case final remove?)
            TextButton(
              onPressed: remove,
              child: Text(context.l10n.deleteCredential),
            ),
        ],
      ),
    ],
  );
}

Future<String?> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String consequence,
  required String action,
  bool requiresReason = false,
  Future<void> Function(String reason)? onConfirmed,
}) async {
  final form = GlobalKey<FormState>();
  var reason = '';
  var busy = false;
  String? failure;
  return showDialog<String>(
    context: context,
    barrierDismissible: onConfirmed == null,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(consequence),
              if (requiresReason) ...[
                const SizedBox(height: DesignTokens.space12),
                AppTextField(
                  decoration: InputDecoration(
                    labelText: context.l10n.confirmReason,
                  ),
                  enabled: !busy,
                  onChanged: (value) => reason = value.trim(),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : context.l10n.errorRejectionReasonRequired,
                ),
              ],
              if (failure case final message?)
                Semantics(liveRegion: true, child: Text(message)),
              if (busy)
                LinearProgressIndicator(
                  semanticsLabel: context.l10n.loadingContent,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: DesignTokens.paletteOf(
                context,
              )['destructive-fill'],
              foregroundColor: DesignTokens.paletteOf(
                context,
              )['destructive-foreground'],
            ),
            onPressed: busy
                ? null
                : () async {
                    if (!form.currentState!.validate()) return;
                    if (onConfirmed == null) {
                      Navigator.pop(context, reason);
                      return;
                    }
                    setDialogState(() {
                      busy = true;
                      failure = null;
                    });
                    try {
                      await onConfirmed(reason);
                      if (context.mounted) Navigator.pop(context, reason);
                    } on Object catch (error) {
                      if (context.mounted) {
                        setDialogState(() {
                          busy = false;
                          failure = localizedError(context, error);
                        });
                      }
                    }
                  },
            child: Text(action),
          ),
        ],
      ),
    ),
  );
}
