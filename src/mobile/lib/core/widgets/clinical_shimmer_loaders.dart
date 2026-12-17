import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer placeholder loading skeleton for clinical card items.
/// Prevents layout thrashing and screen stutter during network calls.
class ClinicalCardShimmer extends StatelessWidget {
  const ClinicalCardShimmer({
    this.height = 110,
    super.key,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final skeleton = Container(
      height: height,
      margin: const EdgeInsets.only(bottom: DesignTokens.space12),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXLarge),
      ),
    );
    return Semantics(
      liveRegion: true,
      label: context.l10n.loadingContent,
      child: MediaQuery.disableAnimationsOf(context)
          ? skeleton
          : Shimmer.fromColors(
              baseColor: base,
              highlightColor: scheme.surface,
              child: skeleton,
            ),
    );
  }
}

/// Shimmer skeleton list placeholder for paginated record lists.
class ClinicalListShimmer extends StatelessWidget {
  const ClinicalListShimmer({
    this.itemCount = 4,
    this.itemHeight = 110,
    super.key,
  });

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(DesignTokens.space16),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: (context, index) => ClinicalCardShimmer(height: itemHeight),
    );
  }
}

/// High-performance memory-optimized image loader for clinical avatars and attachments.
/// Applies explicit memory decoding limits to prevent RAM spikes.
class ClinicalAvatarImage extends StatelessWidget {
  const ClinicalAvatarImage({
    required this.initials,
    this.imageUrl,
    this.size = 54,
    super.key,
  });

  final String initials;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    final colorScheme = Theme.of(context).colorScheme;

    final fallbackWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: vitality.brandGradient,
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.surfaceContainerLowest, width: 2),
      ),
      child: Center(
        child: Text(
          initials,
          style: textTheme.titleMedium?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return fallbackWidget;
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      memCacheWidth: (size * 3).toInt(),
      memCacheHeight: (size * 3).toInt(),
      imageBuilder: (context, imageProvider) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.surfaceContainerLowest, width: 2),
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
        ),
      ),
      placeholder: (context, url) => SizedBox(
        width: size,
        height: size,
        child: const ClinicalCardShimmer(),
      ),
      errorWidget: (context, url, error) => fallbackWidget,
    );
  }
}
