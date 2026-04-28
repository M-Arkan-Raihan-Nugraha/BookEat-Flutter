import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/restaurant_provider.dart';

class RestaurantDetailPage extends ConsumerWidget {
  final String restaurantId;

  const RestaurantDetailPage({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final restaurantAsync = ref.watch(restaurantDetailProvider(restaurantId));
    final reviewsAsync = ref.watch(reviewsProvider(restaurantId));
    final hoursAsync = ref.watch(operatingHoursProvider(restaurantId));

    return restaurantAsync.when(
      data: (restaurant) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              // Cover image
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: AppColors.background.withValues(alpha: 0.7),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: restaurant.coverUrl != null
                      ? CachedNetworkImage(
                          imageUrl: restaurant.coverUrl!,
                          fit: BoxFit.cover,
                          color: Colors.black.withValues(alpha: 0.3),
                          colorBlendMode: BlendMode.darken,
                        )
                      : Container(
                          decoration:
                              const BoxDecoration(gradient: AppColors.heroGradient),
                          child: const Center(
                            child: Icon(Icons.restaurant_rounded,
                                size: 80, color: Colors.white38),
                          ),
                        ),
                ),
              ),

              // Info section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and rating
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              restaurant.name,
                              style:
                                  Theme.of(context).textTheme.headlineLarge,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusFull),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppColors.warning, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  restaurant.avgRating?.toStringAsFixed(1) ??
                                      '—',
                                  style: const TextStyle(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Category chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          restaurant.category,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Address
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 18, color: AppColors.onSurfaceMuted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              restaurant.address,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: AppColors.onSurfaceMuted),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Description
                      Text(
                        restaurant.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceMuted,
                              height: 1.6,
                            ),
                      ),

                      const SizedBox(height: 24),

                      // Operating Hours
                      Text(
                        l10n.openingHours,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      hoursAsync.when(
                        data: (hours) {
                          if (hours.isEmpty) {
                            return Text(
                              '—',
                              style: TextStyle(
                                  color: AppColors.onSurfaceMuted),
                            );
                          }
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                            ),
                            child: Column(
                              children: hours.map((h) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormatter.dayOfWeekName(
                                            h.dayOfWeek),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      Text(
                                        '${h.openTime} - ${h.closeTime}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                        loading: () =>
                            const CircularProgressIndicator(),
                        error: (e, _) => Text('Error: $e'),
                      ),

                      const SizedBox(height: 24),

                      // Reviews
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.reviews,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (restaurant.totalReviews != null)
                            Text(
                              '(${restaurant.totalReviews})',
                              style: TextStyle(
                                  color: AppColors.onSurfaceMuted),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMd),
                              ),
                              child: Center(
                                child: Text(
                                  l10n.noData,
                                  style: TextStyle(
                                      color: AppColors.onSurfaceMuted),
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: reviews.take(5).map((review) {
                              return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                      AppSizes.radiusMd),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor:
                                              AppColors.surfaceVariant,
                                          child: Text(
                                            (review.customerName ?? '?')[0]
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            review.customerName ?? 'User',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                          ),
                                        ),
                                        ...List.generate(5, (i) {
                                          return Icon(
                                            i < review.rating
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            size: 16,
                                            color: AppColors.warning,
                                          );
                                        }),
                                      ],
                                    ),
                                    if (review.comment != null &&
                                        review.comment!.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        review.comment!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  AppColors.onSurfaceMuted,
                                              height: 1.5,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () =>
                            const CircularProgressIndicator(),
                        error: (e, _) => Text('Error: $e'),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Book Now button
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(AppSizes.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(
                  color: AppColors.surfaceVariant,
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: () => context.push(
                    '/booking/datetime/$restaurantId'),
                child: Text(l10n.bookNow),
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}
