import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Notifier managing connectivity/offline state.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  bool get isOffline => state;
  set isOffline(bool value) {
    state = value;
  }
}

/// Provider indicating whether the app is currently in offline mode.
final isOfflineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);

/// Placeholder offline banner widget that informs the patient when network connectivity is lost.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(isOfflineProvider);

    return Column(
      children: [
        if (isOffline)
          Material(
            color: const Color(0xFFF9A825),
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        context.l10n.offlineBannerMessage,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: child),
      ],
    );
  }
}
