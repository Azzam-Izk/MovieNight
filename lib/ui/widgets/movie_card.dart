import 'package:flutter/material.dart';

import '../../config/env_config.dart';
import '../../model/movie_common.dart';
import '../theme/vodex_theme.dart';
import 'vodex_image.dart';

class MovieCard extends StatelessWidget {
  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 150,
    this.aspectRatio = 2 / 3,
  });

  final MovieResult movie;
  final VoidCallback onTap;
  final double? width;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final poster = EnvConfig.posterUrl(movie.posterPath);

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VodexCachedImage(
                      imageUrl: poster,
                      borderRadius: 12,
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: VodexColors.rating.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: VodexColors.rating,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              movie.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: VodexColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VodexColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                movie.releaseYear,
                style: const TextStyle(
                  fontSize: 11,
                  color: VodexColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
