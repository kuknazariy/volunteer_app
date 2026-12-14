import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../data/event.dart';

/// Картка заходу для списків (головний екран та екран Events).
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;
  const EventCard({super.key, required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = event;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AppCard(
          pad: const EdgeInsets.all(12),
          child: Row(children: [
            SizedBox(
                width: 48,
                child: Column(children: [
                  Text(Fmt.monShort(e.start), style: const TextStyle(fontSize: 11, color: kMuted)),
                  Text('${e.start.day}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kDark)),
                  Text(Fmt.wdShort(e.start), style: const TextStyle(fontSize: 11, color: kMuted)),
                ])),
            const SizedBox(width: 12),
            Photo(w: 72, h: 72, radius: 10, url: e.coverUrl),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kDark)),
              const SizedBox(height: 6),
              Text('${Fmt.range(e.start, e.end)}  ·  ${e.location}', style: const TextStyle(fontSize: 13, color: kMuted)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${e.registered} / ${e.capacity} volunteers', style: const TextStyle(fontSize: 12)),
                Tag(e.category),
                if (e.isDraft) const Tag('Draft', bg: Color(0xFFF6EBCB), fg: Color(0xFF7A5B12)),
              ]),
            ])),
            const Icon(Icons.north_east, size: 18, color: kMuted),
          ]),
        ),
      ),
    );
  }
}
