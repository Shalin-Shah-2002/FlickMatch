import 'package:flutter/material.dart';

import '../../models/recommendation_item.dart';

class RecommendationCardWidget extends StatelessWidget {
  const RecommendationCardWidget({
    super.key,
    required this.item,
    required this.isSaved,
    required this.onToggleSave,
  });

  final RecommendationItem item;
  final bool isSaved;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  height: 92,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.posterUrl == null
                      ? const Icon(Icons.movie_creation_outlined)
                      : Image.network(
                          item.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.movie_creation_outlined),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${item.type} • ${item.year} • ⭐ ${item.rating}'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isSaved
                      ? 'Remove from watchlist'
                      : 'Save to watchlist',
                  onPressed: onToggleSave,
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: item.genres
                  .map((genre) => Chip(label: Text(genre)))
                  .toList(),
            ),
            const SizedBox(height: 8),
            Text(item.reasoning, style: theme.textTheme.bodyMedium),
            if (item.watchPlatforms.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Where to watch: ${item.watchPlatforms.join(', ')}'),
            ],
          ],
        ),
      ),
    );
  }
}
