import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env_config.dart';
import '../../cubit/movie_detail/movie_detail_cubit.dart';
import '../../cubit/movie_detail/movie_detail_state.dart';
import '../../model/movie_details.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart';
import '../theme/vodex_theme.dart';
import '../widgets/vodex_image.dart';

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialTitle,
  });

  final int movieId;
  final String? initialTitle;

  Future<void> _launchVideo(BuildContext context, VideoResult video) async {
    final rawUrl = video.youtubeUrl;
    if (rawUrl == null) return;
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open trailer URL')),
      );
    }
  }

  void _openImageLightbox(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black.withValues(alpha: 0.92),
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: VodexCachedImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  borderRadius: 12,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.status == MovieDetailStatus.loading ||
              state.status == MovieDetailStatus.initial) {
            return _buildLoading();
          }

          if (state.status == MovieDetailStatus.error || state.details == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: VodexColors.accent,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Failed to load movie details',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: VodexColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<MovieDetailCubit>()
                          .loadMovieDetail(movieId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final details = state.details!;
          final backdrop = EnvConfig.backdropUrl(
            details.backdropPath ?? details.posterPath,
          );
          final poster = EnvConfig.posterUrl(details.posterPath);
          final currency = NumberFormat.compactCurrency(
            locale: 'en_US',
            symbol: '\$',
          );

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 340,
                pinned: true,
                backgroundColor: VodexColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    details.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      VodexCachedImage(
                        imageUrl: backdrop,
                        borderRadius: 0,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.2),
                              VodexColors.background.withValues(alpha: 0.7),
                              VodexColors.background,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 116,
                            height: 174,
                            child: VodexCachedImage(
                              imageUrl: poster,
                              borderRadius: 12,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  details.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (details.tagline.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '"${details.tagline}"',
                                    style: const TextStyle(
                                      color: VodexColors.textSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    _StatPill(
                                      icon: Icons.star_rounded,
                                      iconColor: VodexColors.rating,
                                      label:
                                          '${details.voteAverage.toStringAsFixed(1)} (${details.voteCount})',
                                    ),
                                    _StatPill(
                                      icon: Icons.schedule_rounded,
                                      iconColor: VodexColors.textSecondary,
                                      label: details.formattedRuntime,
                                    ),
                                    _StatPill(
                                      icon: Icons.calendar_today_rounded,
                                      iconColor: VodexColors.textSecondary,
                                      label: details.releaseYear,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (details.genres.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: details.genres
                              .map(
                                (g) => Chip(
                                  label: Text(g.name),
                                  backgroundColor: VodexColors.surface,
                                  side: const BorderSide(
                                    color: VodexColors.border,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _SectionTitle('Synopsis'),
                      const SizedBox(height: 8),
                      Text(
                        details.overview.isEmpty
                            ? 'No synopsis available.'
                            : details.overview,
                        style: const TextStyle(
                          color: VodexColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SectionTitle('Production Stats'),
                      const SizedBox(height: 12),
                      _buildProductionStats(details, currency),
                      if (state.videos.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _SectionTitle('Trailers & Videos'),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 155,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.videos.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final video = state.videos[index];
                              return _VideoCard(
                                video: video,
                                onTap: () => _launchVideo(context, video),
                              );
                            },
                          ),
                        ),
                      ],
                      if (state.images != null &&
                          (state.images!.backdrops.isNotEmpty ||
                              state.images!.posters.isNotEmpty)) ...[
                        const SizedBox(height: 24),
                        _SectionTitle('Media Gallery'),
                        const SizedBox(height: 12),
                        _buildMediaGallery(context, state.images!),
                      ],
                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductionStats(MovieDetails details, NumberFormat currency) {
    final studios = details.productionCompanies.map((c) => c.name).join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VodexColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VodexColors.border),
      ),
      child: Column(
        children: [
          _StatRow(label: 'Status', value: details.status),
          const Divider(height: 18),
          _StatRow(
            label: 'Budget',
            value: details.budget > 0 ? currency.format(details.budget) : 'N/A',
          ),
          const Divider(height: 18),
          _StatRow(
            label: 'Revenue',
            value:
                details.revenue > 0 ? currency.format(details.revenue) : 'N/A',
          ),
          const Divider(height: 18),
          _StatRow(
            label: 'Studios',
            value: studios.isEmpty ? 'N/A' : studios,
          ),
        ],
      ),
    );
  }

  Widget _buildMediaGallery(BuildContext context, MovieImages images) {
    final galleryItems = [
      ...images.backdrops.take(10),
      ...images.posters.take(6),
    ];

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: galleryItems.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = galleryItems[index];
          final thumbUrl = EnvConfig.imageUrl(item.filePath, size: 'w500');
          final fullUrl = EnvConfig.imageUrl(item.filePath, size: 'original');
          return GestureDetector(
            onTap: () {
              if (fullUrl != null) {
                _openImageLightbox(context, fullUrl);
              }
            },
            child: SizedBox(
              width: 210,
              child: VodexCachedImage(
                imageUrl: thumbUrl,
                borderRadius: 12,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SizedBox(height: 40),
          VodexShimmerBox(height: 260, borderRadius: 16),
          SizedBox(height: 16),
          VodexShimmerBox(width: 220, height: 24),
          SizedBox(height: 12),
          VodexShimmerBox(height: 100),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: VodexColors.textPrimary,
          ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: VodexColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VodexColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: VodexColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              color: VodexColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: VodexColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.video,
    required this.onTap,
  });

  final VideoResult video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: VodexColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: VodexColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VodexCachedImage(
                      imageUrl: video.youtubeThumbnailUrl,
                      borderRadius: 0,
                    ),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: VodexColors.accent.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VodexColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      video.type.label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: VodexColors.textSecondary,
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
