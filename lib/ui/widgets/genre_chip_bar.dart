import 'package:flutter/material.dart';

import '../../model/movie_list.dart';
import '../theme/vodex_theme.dart';

class GenreChipBar extends StatelessWidget {
  const GenreChipBar({
    super.key,
    required this.genres,
    required this.selectedGenreId,
    required this.onSelected,
  });

  final List<Genre> genres;
  final int? selectedGenreId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: genres.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedGenreId == null;
            return _GenreChip(
              label: 'All',
              isSelected: isSelected,
              onTap: () => onSelected(null),
            );
          }

          final genre = genres[index - 1];
          final isSelected = selectedGenreId == genre.id;
          return _GenreChip(
            label: genre.name,
            isSelected: isSelected,
            onTap: () => onSelected(genre.id),
          );
        },
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: VodexColors.accent,
      backgroundColor: VodexColors.surface,
      side: BorderSide(
        color: isSelected ? VodexColors.accent : VodexColors.border,
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : VodexColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
      ),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
