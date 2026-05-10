import 'package:flutter/material.dart';

import '../../models/preference_card_model.dart';

class PreferenceCardWidget extends StatelessWidget {
  const PreferenceCardWidget({
    super.key,
    required this.card,
    required this.progressText,
  });

  final PreferenceCardModel card;
  final String progressText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(label: Text(card.category)),
                const Spacer(),
                Text(progressText, style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 20),
            CircleAvatar(radius: 28, child: Icon(card.icon, size: 28)),
            const SizedBox(height: 16),
            Text(
              card.label,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(card.description, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
