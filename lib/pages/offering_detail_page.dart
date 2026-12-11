import 'package:flutter/material.dart';

import '../models/offering.dart';
import '../widgets/pressable.dart';

class OfferingDetailPage extends StatelessWidget {
  const OfferingDetailPage({super.key, required this.offering});

  final Offering offering;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(offering.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Icon(offering.icon, size: 44),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            offering.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (offering.price != null) ...[
            const SizedBox(height: 6),
            Text(
              offering.price!,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(offering.description, style: theme.textTheme.bodyLarge),
          if (offering.features.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text("What's included", style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final f in offering.features)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.check_circle, color: scheme.primary),
                title: Text(f),
              ),
          ],
          const SizedBox(height: 24),
          Pressable(
            pressedScale: 0.97,
            child: FilledButton.icon(
              icon: const Icon(Icons.mail_outline),
              label: const Text('Get in touch'),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact flow not wired up yet.')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
