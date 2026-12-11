import 'package:flutter/material.dart';

import '../models/offering.dart';
import 'offering_detail_page.dart';
import '../widgets/pressable.dart';

/// Reusable list page used for both Services and Products.
class OfferingListPage extends StatelessWidget {
  const OfferingListPage({super.key, required this.title, required this.items});

  final String title;
  final List<Offering> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final item = items[i];
          return Pressable(
            pressedScale: 0.98,
            haptic: false,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                leading: CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Icon(item.icon),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(item.summary),
                trailing: item.price == null
                    ? const Icon(Icons.chevron_right)
                    : Text(
                        item.price!,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OfferingDetailPage(offering: item),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
