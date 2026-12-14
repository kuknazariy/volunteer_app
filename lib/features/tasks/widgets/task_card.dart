import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../data/task.dart';

/// Картка завдання (канбан-дошка та екран My tasks).
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final ValueChanged<TaskStatus> onMove;
  final VoidCallback onDelete;
  const TaskCard({super.key, required this.task, required this.onTap, required this.onMove, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final t = task;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AppCard(
          pad: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(t.category.toUpperCase(), style: const TextStyle(fontSize: 10, color: kGreen, fontWeight: FontWeight.w700))),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, size: 18),
                onSelected: (v) => v == 'delete' ? onDelete() : onMove(TaskStatus.values.byName(v)),
                itemBuilder: (_) => [
                  for (final s in TaskStatus.values) PopupMenuItem(value: s.name, child: Text('Move to ${s.label}')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete task')),
                ],
              ),
            ]),
            Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kDark)),
            if (t.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(t.description, style: const TextStyle(fontSize: 13, color: kMuted)),
            ],
            const SizedBox(height: 8),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              Icon(t.status == TaskStatus.completed ? Icons.check_circle_outline : Icons.calendar_today_outlined, size: 14, color: kGreen),
              Text(Fmt.dateTimeShort(t.due), style: const TextStyle(fontSize: 12)),
              if (t.urgent && t.status != TaskStatus.completed) const Tag('Due now', bg: Color(0xFFF6EBCB), fg: Color(0xFF7A5B12)),
            ]),
            const Divider(height: 20),
            Row(children: [
              const Icon(Icons.person_outline, size: 16, color: kGreen),
              const SizedBox(width: 4),
              Expanded(child: Text(t.assignees.isEmpty ? 'Unassigned' : t.assignees.map((n) => n.split(' ').first).join(' & '), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
              const Icon(Icons.chat_bubble_outline, size: 14, color: kMuted),
              Text(' ${t.comments}', style: const TextStyle(fontSize: 12)),
            ]),
          ]),
        ),
      ),
    );
  }
}
