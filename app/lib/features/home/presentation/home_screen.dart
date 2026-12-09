import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/formatting/formatters_provider.dart';
import '../../../core/formatting/l10n.dart';
import '../../../core/media/photo_source.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/action_slab.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/section_label.dart';
import '../../../data/media/photo_storage.dart';
import '../../../domain/models/catch.dart';
import '../../../domain/models/trip.dart';
import '../../common/species_label.dart';
import '../../common/trip_row.dart';
import '../../trip/application/trip_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _starting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_recoverLostPhoto());
  }

  /// Android may kill the app while the camera is open; the photo comes
  /// back on the next launch. With a trip running, the catch continues.
  Future<void> _recoverLostPhoto() async {
    final String? path;
    try {
      path = await ref.read(photoSourceProvider).recoverLost();
    } on Exception {
      return;
    }
    if (path == null || !mounted) return;
    final trip = await ref.read(tripRepositoryProvider).activeTrip();
    if (trip == null || !mounted) return;
    unawaited(context.push(AppRoutes.capture(trip.id, photo: path)));
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      await ref.read(tripControllerProvider).startTrip();
      if (mounted) await context.push(AppRoutes.activeTrip);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = ref.watch(activeTripProvider).value;
    final recent = ref.watch(recentTripsProvider).value ?? const [];
    final past = recent.where((o) => !o.trip.isActive).toList();
    // The newest catch with a photo: the home leads with a picture.
    final last = (ref.watch(allCatchesProvider).value ?? const [])
        .lastWhereOrNull((c) => c.coverPhoto != null);
    final f = context.formatters(ref);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  PiscatioSizes.gutter,
                  20,
                  PiscatioSizes.gutter,
                  8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.weekdayDate(ref.read(clockProvider).now()),
                            style: text.bodyMedium!.copyWith(
                              color: context.palette.muted,
                            ),
                          ),
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.homeGreeting,
                              style: text.headlineLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Only the float: the full wordmark is for the cover card
                    // and the first launch.
                    Semantics(
                      label: l10n.appTitle,
                      child: FloatMark(
                        height: 40,
                        ink: scheme.onSurface,
                        bottom: scheme.surface,
                        line: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (active != null)
              SliverToBoxAdapter(child: _ActiveTripBanner(trip: active)),
            if (last != null) SliverToBoxAdapter(child: _LastCatch(item: last)),
            if (past.isEmpty && active == null)
              const SliverToBoxAdapter(child: _FirstTrip())
            else if (past.isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionLabel(l10n.homeRecentTrips)),
              SliverList.builder(
                itemCount: past.length,
                itemBuilder: (context, i) => TripRow(
                  overview: past[i],
                  onTap: () => context.push(AppRoutes.trip(past[i].trip.id)),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(
          PiscatioSizes.gutter,
          8,
          PiscatioSizes.gutter,
          12,
        ),
        child: active == null
            ? ActionSlab(
                label: l10n.startTripAction,
                icon: Icons.phishing_rounded,
                onPressed: _starting ? null : _start,
              )
            : ActionSlab(
                label: l10n.resumeTripAction,
                icon: Icons.play_arrow_rounded,
                onPressed: () => context.push(AppRoutes.activeTrip),
              ),
      ),
    );
  }
}

/// A trip is running: show its clock big, tap to go back to it.
class _ActiveTripBanner extends ConsumerWidget {
  const _ActiveTripBanner({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final now =
        ref.watch(nowTickerProvider).value ?? ref.read(clockProvider).now();
    final catches = ref.watch(tripCatchesProvider(trip.id)).value ?? const [];
    const fg = PiscatioColors.offWhite;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PiscatioSizes.gutter,
        12,
        PiscatioSizes.gutter,
        8,
      ),
      child: Material(
        // On the dark theme the page itself is deep water: lift the block.
        color: Theme.of(context).brightness == Brightness.dark
            ? PiscatioColors.navy3
            : PiscatioColors.navy,
        borderRadius: BorderRadius.circular(PiscatioRadii.slab),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.activeTrip),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.activeTripLabel,
                  style: text.titleSmall!.copyWith(
                    color: PiscatioColors.slateOnDark,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    Formatters.timer(trip.duration(now)),
                    maxLines: 1,
                    style: text.displayMedium!.copyWith(
                      color: fg,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.catchCount(catches.length),
                  style: text.titleMedium!.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The most recent catch, photo first: what the person caught last.
class _LastCatch extends ConsumerWidget {
  const _LastCatch({required this.item});

  final Catch item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final f = context.formatters(ref);
    final text = Theme.of(context).textTheme;
    final root = ref.watch(photoRootProvider).value;
    final photo = item.coverPhoto;
    final record = ref.watch(catchRecordProvider(item.id)).isRecord;
    final species =
        ref.watch(speciesNameProvider(item.speciesId)) ?? l10n.speciesUnknown;
    final measure = item.lengthMillimeters != null
        ? f.length(item.lengthMillimeters!)
        : item.weightGrams != null
        ? f.weight(item.weightGrams!)
        : null;
    const fg = PiscatioColors.offWhite;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PiscatioSizes.gutter,
        12,
        PiscatioSizes.gutter,
        8,
      ),
      child: Material(
        color: PiscatioColors.navy,
        borderRadius: BorderRadius.circular(PiscatioRadii.slab),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.catchDetail(item.id)),
          child: SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photo != null && root != null) ...[
                  Image.file(
                    resolvePhoto(root, photo.relativePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  ),
                  // Keeps the text readable over any photo.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.35, 1],
                        colors: [Color(0x000E2340), Color(0xDD0E2340)],
                      ),
                    ),
                  ),
                ],
                if (record)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.palette.record,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(
                          l10n.cardRecord,
                          style: text.labelMedium!.copyWith(
                            color: context.palette.onRecord,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeLastCatch,
                        style: text.labelMedium!.copyWith(
                          color: PiscatioColors.slateOnDark,
                        ),
                      ),
                      Text(
                        species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge!.copyWith(color: fg),
                      ),
                      if (measure != null)
                        Text(
                          measure,
                          style: text.displayMedium!.copyWith(color: fg),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty state: the first trip is the only thing to do here.
class _FirstTrip extends StatelessWidget {
  const _FirstTrip();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PiscatioSizes.gutter,
        48,
        PiscatioSizes.gutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeEmptyTitle, style: text.headlineLarge),
          const SizedBox(height: 12),
          Text(
            l10n.homeEmptyBody,
            style: text.bodyLarge!.copyWith(color: context.palette.muted),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.pastTrip),
            icon: const Icon(Icons.history_rounded),
            label: Text(l10n.pastTripAction),
          ),
        ],
      ),
    );
  }
}
