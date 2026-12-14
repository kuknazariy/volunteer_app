import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../events/data/event.dart';
import '../events/event_form_page.dart';
import '../events/event_page.dart';
import '../events/state/events_provider.dart';
import '../events/widgets/event_card.dart';
import '../volunteers/state/volunteers_provider.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final VoidCallback onOpenEvents;
  final VoidCallback onOpenImpact;
  const HomePage({super.key, required this.userName, required this.onOpenEvents, required this.onOpenImpact});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _cats = ['All events', ...kCategories];
  // Ефемерний стан (лише цей екран): категорія й текст пошуку на головній
  String _cat = 'All events';
  String _q = '';

  void _openEvent(String id) => Navigator.push(
      context, MaterialPageRoute(settings: const RouteSettings(name: 'event_details'), builder: (_) => EventPage(eventId: id)));

  void _add() => Navigator.push(
      context, MaterialPageRoute(settings: const RouteSettings(name: 'create_event'), builder: (_) => const EventFormPage()));

  Widget _fit(bool wide, Widget w) => wide ? Expanded(child: w) : w;

  Widget _stat(IconData i, String v, String l, String s) => Expanded(
        child: AppCard(
            pad: const EdgeInsets.all(14),
            child: Row(children: [
              if (isWide(context)) ...[Icon(i, color: kGreen), const SizedBox(width: 12)],
              Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kDark)),
                Text(l, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                Text(s, style: const TextStyle(fontSize: 11, color: kMuted)),
              ])),
            ])),
      );

  Widget _hero(Event e, bool wide) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AppCard(
          color: kTag,
          pad: EdgeInsets.zero,
          child: Flex(direction: wide ? Axis.horizontal : Axis.vertical, children: [
            if (!wide) Photo(h: 180, radius: 16, url: e.coverUrl),
            _fit(
                wide,
                Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('YOUR NEXT EVENT · ${Fmt.dateLong(e.start).toUpperCase()}', style: const TextStyle(fontSize: 11, color: kMuted, fontWeight: FontWeight.w600)),
                      gap8,
                      Text(e.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kDark)),
                      gap8,
                      Text('${Fmt.range(e.start, e.end)} · ${e.location}', style: const TextStyle(color: kMuted)),
                      gap16,
                      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, children: [
                        GreenButton('Manage event', icon: Icons.arrow_forward, onTap: () => _openEvent(e.id)),
                        Muted('${e.registered} people, one purpose'),
                      ]),
                    ]))),
            if (wide) Expanded(child: SizedBox(height: 240, child: Photo(radius: 0, url: e.coverUrl))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final events = context.watch<EventsProvider>();
    final volunteers = context.watch<VolunteersProvider>();
    final next = events.next;
    final upcoming = events.upcoming
        .where((e) => (_cat == 'All events' || e.category == _cat) &&
            (_q.isEmpty || '${e.title} ${e.location} ${e.category}'.toLowerCase().contains(_q.toLowerCase())))
        .toList();
    final shown = upcoming.take(3).toList();

    Widget list;
    if (events.loading && events.all.isEmpty) {
      list = const LoadingView();
    } else if (events.error != null && events.all.isEmpty) {
      list = ErrorView(message: events.error!, onRetry: () => events.load(force: true));
    } else if (shown.isEmpty) {
      list = const EmptyView(text: 'No events match your search.');
    } else {
      list = Column(children: [for (final e in shown) EventCard(event: e, onTap: () => _openEvent(e.id))]);
    }

    return Stack(children: [
      PageBody(children: [
        H1('Good morning, ${widget.userName}.'),
        gap8,
        const Muted('A little of your time. A lasting difference for your community.'),
        gap16,
        if (!wide) GreenButton('Create new event', icon: Icons.add, onTap: _add),
        if (!wide) gap16,
        if (next != null) _hero(next, wide),
        gap16,
        Row(children: [
          _stat(Icons.event_available, '${events.upcoming.length}', 'Upcoming events', 'This month'),
          const SizedBox(width: 12),
          _stat(Icons.groups_outlined, '${volunteers.all.length}', 'Active volunteers', 'In your events'),
          const SizedBox(width: 12),
          _stat(Icons.favorite_border, '342', 'Hours contributed', 'Together'), // заглушка
        ]),
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: widget.onOpenImpact, child: const Text('View impact →', style: TextStyle(fontWeight: FontWeight.w700)))),
        TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name, cause, or location')),
        gap16,
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in _cats)
            ChoiceChip(
              label: Text(c),
              selected: _cat == c,
              selectedColor: kGreen,
              labelStyle: TextStyle(color: _cat == c ? Colors.white : kDark),
              showCheckmark: false,
              onSelected: (_) => setState(() => _cat = c),
            ),
        ]),
        gap24,
        Row(children: [
          const H3('Upcoming events'),
          const SizedBox(width: 8),
          Muted('${upcoming.length} events'),
          const Spacer(),
          TextButton(onPressed: widget.onOpenEvents, child: const Text('View all events →', style: TextStyle(fontWeight: FontWeight.w700))),
        ]),
        gap8,
        list,
        const SizedBox(height: 80),
      ]),
      if (wide)
        Positioned(
            right: 32,
            bottom: 24,
            child: FloatingActionButton.extended(
                backgroundColor: kGreen,
                foregroundColor: Colors.white,
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Add event'))),
    ]);
  }
}
