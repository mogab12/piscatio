import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatting/formatters_provider.dart';
import '../../core/formatting/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/photo_thumb.dart';
import '../../domain/models/trip.dart';

/// A trip in the logbook grid: its best photo, the place and date over it,
/// and the catch count in a badge.
class TripTile extends ConsumerWidget {
  const TripTile({super.key, required this.overview, this.onTap});

  final TripOverview overview;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final f = context.formatters(ref);
    final text = Theme.of(context).textTheme;
    final trip = overview.trip;
    const fg = PiscatioColors.offWhite;
    return Material(
      color: PiscatioColors.navy,
      borderRadius: BorderRadius.circular(PiscatioRadii.field),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            fit: StackFit.expand,
            children: [
              if (overview.coverPhotoPath != null) ...[
                PhotoThumb(
                  relativePath: overview.coverPhotoPath,
                  size: box.maxWidth,
                  radius: 0,
                ),
                // Keeps the text readable over any photo.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.3, 1],
                      colors: [Color(0x000E2340), Color(0xDD0E2340)],
                    ),
                  ),
                ),
              ] else
                const Align(
                  alignment: Alignment(0, -0.35),
                  child: Icon(
                    Icons.phishing_outlined,
                    size: 40,
                    color: PiscatioColors.slateOnDark,
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: Semantics(
                  label: l10n.catchCount(overview.catchCount),
                  excludeSemantics: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: PiscatioColors.lime,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2,
                      ),
                      child: Text(
                        '${overview.catchCount}',
                        style: text.headlineSmall!.copyWith(
                          color: PiscatioColors.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (trip.locationName != null)
                      Text(
                        trip.locationName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall!.copyWith(color: fg),
                      ),
                    Text(
                      f.weekdayDate(trip.startedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(
                        color: PiscatioColors.slateOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
