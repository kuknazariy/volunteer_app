import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../events/state/events_provider.dart';
import '../tasks/data/task.dart';
import '../tasks/state/tasks_provider.dart';
import '../volunteers/state/volunteers_provider.dart';

/// Вкладка Impact: CustomScrollView зі слівера SliverToBoxAdapter, SliverGrid і SliverList.
class ImpactPage extends StatelessWidget {
  const ImpactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventsProvider>();
    final tasks = context.watch<TasksProvider>();
    final volunteers = context.watch<VolunteersProvider>();
    final pad = isWide(context) ? 32.0 : 16.0;
    final done = tasks.all.where((t) => t.status == TaskStatus.completed).toList()..sort((a, b) => b.due.compareTo(a.due));
    final stats = [
      ('Events', '${events.all.length}', Icons.event_available),
      ('Volunteers', '${volunteers.all.length}', Icons.groups_outlined),
      ('Tasks completed', '${done.length}', Icons.check_circle_outline),
      ('Hours contributed', '342', Icons.favorite_border), // заглушка: реальні дані - з Firestore
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: CustomScrollView(slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 16),
            sliver: const SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [H1('Impact'), gap8, Muted('Small acts add up. Here is what your community achieved.')]),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 260, mainAxisExtent: 110, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemCount: stats.length,
              itemBuilder: (context, i) => AppCard(
                  child: Row(children: [
                Icon(stats[i].$3, color: kGreen),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(stats[i].$2, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kDark)),
                  Text(stats[i].$1, style: const TextStyle(fontSize: 12, color: kMuted)),
                ])),
              ])),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 24, pad, 8),
            sliver: const SliverToBoxAdapter(child: H3('Recently completed')),
          ),
          if (done.isEmpty)
            const SliverToBoxAdapter(child: EmptyView(text: 'No completed tasks yet.'))
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
              sliver: SliverList.builder(
                itemCount: done.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                      pad: const EdgeInsets.all(12),
                      child: Row(children: [
                        const Icon(Icons.check_circle, color: kGreen, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(done[i].title, style: const TextStyle(fontWeight: FontWeight.w600))),
                        Text(Fmt.dateTimeShort(done[i].due), style: const TextStyle(fontSize: 12, color: kMuted)),
                      ])),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
