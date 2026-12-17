import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

final identityRouteObserver = RouteObserver<ModalRoute<dynamic>>();

bool get canRevealCnic =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class CnicRevealDialog extends ConsumerStatefulWidget {
  const CnicRevealDialog({required this.masked, super.key});

  final String masked;

  @override
  ConsumerState<CnicRevealDialog> createState() => _CnicRevealDialogState();
}

class _CnicRevealDialogState extends ConsumerState<CnicRevealDialog>
    with WidgetsBindingObserver, RouteAware {
  final _password = TextEditingController();
  ModalRoute<dynamic>? _route;
  Timer? _timer;
  String? _visible;
  String? _validationMessage;
  Object? _error;
  bool _busy = false;
  bool _obscurePassword = true;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    identityRouteObserver.unsubscribe(this);
    _route = route;
    if (route != null) identityRouteObserver.subscribe(this, route);
  }

  void _clear() {
    _timer?.cancel();
    _revision++;
    _password.clear();
    if (mounted) {
      setState(() {
        _visible = null;
        _validationMessage = null;
        _error = null;
        _busy = false;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _clear();
  }

  @override
  void didPushNext() => _clear();

  @override
  void didPop() => _clear();

  Future<void> _confirm() async {
    if (_busy || !canRevealCnic || ref.read(authControllerProvider) is! Authenticated) {
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _validationMessage = context.l10n.c1PasswordRequired);
      return;
    }
    final revision = ++_revision;
    final password = _password.text;
    _password.clear();
    setState(() {
      _busy = true;
      _validationMessage = null;
      _error = null;
    });
    try {
      final value = await ref.read(refinementApiProvider).revealCnic(password);
      if (!mounted || revision != _revision || _route?.isCurrent != true) {
        return;
      }
      if (value != null) {
        setState(() => _visible = value);
        _timer = Timer(const Duration(seconds: 30), _clear);
      }
    } on Object catch (error) {
      if (mounted && revision == _revision) setState(() => _error = error);
    } finally {
      if (mounted && revision == _revision) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _visible = null;
    _password.dispose();
    identityRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (next is! Authenticated ||
          (previous is Authenticated && previous.user.id != next.user.id)) {
        _clear();
      }
    });
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.c1RevealCnic),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.c1RevealNotice),
          const SizedBox(height: 12),
          SelectionContainer.disabled(
            child: ExcludeSemantics(
              excluding: _visible != null,
              child: Text(
                _visible ?? widget.masked,
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
          if (_visible == null)
            TextField(
              controller: _password,
              obscureText: _obscurePassword,
              enableInteractiveSelection: false,
              enableSuggestions: false,
              autocorrect: false,
              enabled: !_busy,
              decoration: InputDecoration(
                labelText: l10n.c1CurrentPassword,
                errorText: _validationMessage,
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? l10n.showPassword
                      : l10n.hidePassword,
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: _busy
                      ? null
                      : () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                ),
              ),
              onChanged: (_) {
                if (_validationMessage != null) {
                  setState(() => _validationMessage = null);
                }
              },
              onSubmitted: (_) => unawaited(_confirm()),
            ),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                localizedError(context, error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.mobileCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : (_visible == null ? _confirm : _clear),
          child: Text(_visible == null ? l10n.c1RevealCnic : l10n.c1HideCnic),
        ),
      ],
    );
  }
}
