import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../app/colors.dart';
import '../../../domain/models/visit.dart';

class VisitTile extends StatelessWidget {
  const VisitTile(this.visit, {super.key});
  final Visit visit;
  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (visit.status) {
      Status.synced => (
        'Synced',
        const Color(0xff146746),
        Icons.check_circle_outline,
      ),
      Status.pending => ('Pending', const Color(0xff875000), Icons.schedule),
      Status.failed => ('Failed', const Color(0xffb32927), Icons.error_outline),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe1e8e3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            visit.shop,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ink,
            ),
          ),
          Text(visit.outcome.label),
          if (visit.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(visit.notes),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                DateFormat('MMM d, y · h:mm a').format(visit.time),
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: color),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
