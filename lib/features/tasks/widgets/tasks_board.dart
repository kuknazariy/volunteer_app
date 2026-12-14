import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/widgets.dart';
import '../data/task.dart';
import '../state/tasks_provider.dart';
import '../task_form_page.dart';
import 'task_card.dart';

/// Канбан-дошка завдань заходу з перетягуванням між колонками.
class TasksBoard extends StatelessWidget {
  final String eventId;
  const TasksBoard({super.key, required this.eventId});

  void _openForm(BuildContext context, {Task? task, TaskStatus status = TaskStatus.todo}) => Navigator.push(
      context,
      MaterialPageRoute(
          settings: const RouteSettings(name: 'task_form'),
          builder: (_) => TaskFormPage(eventId: eventId, task: task, initialStatus: status)));

  Widget _column(BuildContext context, TasksProvider p, TaskStatus status) {
    final list = p.byStatus(eventId, status);
    return DragTarget<Task>(
      onAcceptWithDetails: (d) => p.move(d.data, status),
      builder: (context, _, __) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFEBEFE8), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('● ${status.label}', style: const TextStyle(fontWeight: FontWeight.w700, color: kDark)),
            const SizedBox(width: 8),
            Tag('${list.length}', bg: Colors.white),
            const Spacer(),
            IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.add, size: 18), onPressed: () => _openForm(context, status: status)),
          ]),
          gap8,
          for (final t in list)
            LongPressDraggable<Task>(
              data: t,
              feedback: Material(color: Colors.transparent, child: SizedBox(width: 280, child: _card(context, p, t))),
              childWhenDragging: Opacity(opacity: 0.4, child: _card(context, p, t)),
              child: _card(context, p, t),
            ),
          TextButton.icon(onPressed: () => _openForm(context, status: status), icon: const Icon(Icons.add, size: 16), label: const Text('Add task')),
        ]),
      ),
    );
  }

  Widget _card(BuildContext context, TasksProvider p, Task t) => TaskCard(
        task: t,
        onTap: () => _openForm(context, task: t),
        onMove: (s) => p.move(t, s),
        onDelete: () => p.remove(t.id),
      );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Consumer<TasksProvider>(builder: (context, p, _) {
      if (p.loading && p.all.isEmpty) return const LoadingView();
      if (p.error != null && p.all.isEmpty) return ErrorView(message: p.error!, onRetry: () => p.load(force: true));
      final total = p.forEvent(eventId).length;
      final done = p.byStatus(eventId, TaskStatus.completed).length;
      final pct = (p.progress(eventId) * 100).round();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppCard(
            color: kTag,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Every task moves us forward.', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: kDark)),
              Muted('$done of $total tasks completed'),
              gap8,
              Row(children: [
                const Text('Event readiness  ', style: TextStyle(fontSize: 12)),
                Expanded(child: LinearProgressIndicator(value: pct / 100, minHeight: 6, color: kGreen, backgroundColor: Colors.white)),
                Text('  $pct%', style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ])),
        gap16,
        Align(alignment: Alignment.centerRight, child: GreenButton('Add task', icon: Icons.add, onTap: () => _openForm(context))),
        gap16,
        if (wide)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final s in TaskStatus.values) ...[Expanded(child: _column(context, p, s)), if (s != TaskStatus.completed) const SizedBox(width: 16)],
          ])
        else
          for (final s in TaskStatus.values) ...[_column(context, p, s), gap16],
      ]);
    });
  }
}
