import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import '../events/state/events_provider.dart';
import 'data/task.dart';
import 'state/tasks_provider.dart';
import 'task_form_page.dart';
import 'widgets/task_card.dart';

/// Вкладка My tasks: усі завдання з фільтром за статусом (ListView.builder).
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  void _open(BuildContext context, {Task? task}) {
    final events = context.read<EventsProvider>();
    final eventId = task?.eventId ?? (events.next?.id ?? '');
    if (eventId.isEmpty) return;
    Navigator.push(context, MaterialPageRoute(settings: const RouteSettings(name: 'task_form'), builder: (_) => TaskFormPage(eventId: eventId, task: task)));
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Consumer<TasksProvider>(builder: (context, p, _) {
      if (p.loading && p.all.isEmpty) return const LoadingView();
      if (p.error != null && p.all.isEmpty) return ErrorView(message: p.error!, onRetry: () => p.load(force: true));
      final items = p.visible;
      final header = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 12, children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [H1('My tasks'), Muted('Everything assigned across your events.')]),
          GreenButton('Add task', icon: Icons.add, onTap: () => _open(context)),
        ]),
        gap16,
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: const Text('All'),
            selected: p.filter == null,
            selectedColor: kGreen,
            showCheckmark: false,
            labelStyle: TextStyle(color: p.filter == null ? Colors.white : kDark),
            onSelected: (_) => p.setFilter(null),
          ),
          for (final s in TaskStatus.values)
            ChoiceChip(
              label: Text(s.label),
              selected: p.filter == s,
              selectedColor: kGreen,
              showCheckmark: false,
              labelStyle: TextStyle(color: p.filter == s ? Colors.white : kDark),
              onSelected: (_) => p.setFilter(s),
            ),
        ]),
        gap16,
      ]);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: () => p.load(force: true),
            child: ListView.builder(
              padding: EdgeInsets.all(wide ? 32 : 16),
              itemCount: items.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) return header;
                if (i == items.length + 1) return items.isEmpty ? const EmptyView(text: 'No tasks here yet.') : const SizedBox(height: 40);
                final t = items[i - 1];
                return TaskCard(task: t, onTap: () => _open(context, task: t), onMove: (s) => p.move(t, s), onDelete: () => p.remove(t.id));
              },
            ),
          ),
        ),
      );
    });
  }
}
