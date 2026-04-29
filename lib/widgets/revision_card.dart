// lib/widgets/revision_card.dart

import 'package:flutter/material.dart';
import '../models/revision.dart';

class RevisionCard extends StatelessWidget {
  final Revision revision;
  final ValueChanged<bool?> onCheckboxChanged;
  final VoidCallback onDelete;

  const RevisionCard({
    super.key,
    required this.revision,
    required this.onCheckboxChanged,
    required this.onDelete,
  });

  Color _prioriteColor(BuildContext context) {
    switch (revision.priorite) {
      case 'Haute':
        return Colors.red.shade400;
      case 'Moyenne':
        return Colors.orange.shade400;
      case 'Basse':
        return Colors.green.shade400;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _prioriteIcon() {
    switch (revision.priorite) {
      case 'Haute':
        return Icons.keyboard_double_arrow_up;
      case 'Moyenne':
        return Icons.drag_handle;
      case 'Basse':
        return Icons.keyboard_double_arrow_down;
      default:
        return Icons.flag_outlined;
    }
  }

  // Formate 'yyyy-MM-dd' → 'dd/MM/yyyy'
  String _formatDate(String raw) {
    try {
      final parts = raw.split('-');
      if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    } catch (_) {}
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final prioriteColor = _prioriteColor(context);
    final isRevised = revision.estRevise;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      elevation: isRevised ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isRevised
            ? BorderSide(color: Colors.green.shade200, width: 1)
            : BorderSide.none,
      ),
      color: isRevised ? colorScheme.surfaceContainerHighest.withValues(alpha:0.5) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // Checkbox
            Checkbox(
              value: isRevised,
              onChanged: onCheckboxChanged,
              activeColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Indicateur de priorité
            Container(
              width: 4,
              height: 40,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: prioriteColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Contenu principal
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    revision.sujet,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration:
                              isRevised ? TextDecoration.lineThrough : null,
                          color: isRevised
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 12, color: colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(revision.dateRevision),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(width: 10),
                      Icon(_prioriteIcon(), size: 12, color: prioriteColor),
                      const SizedBox(width: 2),
                      Text(
                        revision.priorite,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: prioriteColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Bouton supprimer
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: colorScheme.error, size: 20),
              onPressed: onDelete,
              tooltip: 'Supprimer',
            ),
          ],
        ),
      ),
    );
  }
}
