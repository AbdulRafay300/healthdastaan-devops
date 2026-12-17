import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';

class PublicFeatureGate extends ConsumerWidget {
  const PublicFeatureGate({
    required this.feature,
    required this.child,
    super.key,
  });
  final String feature;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disabled =
        ref.watch(publicFeaturesProvider).asData?.value[feature] == false;
    if (!disabled) return child;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.c1Unavailable)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(localizedErrorCode(context, 'FEATURE_DISABLED')),
              ),
              TextButton(
                onPressed: () => ref.invalidate(publicFeaturesProvider),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
