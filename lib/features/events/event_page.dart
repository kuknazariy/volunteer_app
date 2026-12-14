import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../tasks/state/tasks_provider.dart';
import '../tasks/widgets/tasks_board.dart';
import '../volunteers/widgets/volunteer_list.dart';
import 'data/event.dart';
import 'event_form_page.dart';
import 'state/events_provider.dart';

/// Перегляд заходу: Overview (опис, волонтери) та Tasks (канбан-дошка).
class EventPage extends StatefulWidget {
  final String eventId;
  final int initialTab;
  const EventPage({super.key, required this.eventId, this.initialTab = 0});
  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  late int _tab = widget.initialTab;

  void _edit(Event e) => Navigator.push(
      context, MaterialPageRoute(settings: const RouteSettings(name: 'edit_event'), builder: (_) => EventFormPage(event: e)));

  Widget _essentials(Event e) => Column(children: [
        AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const H3('Event essentials'),
          gap16,
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.calendar_today_outlined, size: 18, color: kGreen),
            const SizedBox(width: 10),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Fmt.dateLong(e.start), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(Fmt.range(e.start, e.end), style: const TextStyle(color: kMuted, fontSize: 13)),
            ])),
          ]),
          gap16,
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.place_outlined, size: 18, color: kGreen),
            const SizedBox(width: 10),
            Expanded(child: Text(e.location, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          gap8,
          Container(
              height: 120,
              decoration: BoxDecoration(color: const Color(0xFFE6EDE3), borderRadius: BorderRadius.circular(10)),
              child: const Center(child: Icon(Icons.location_on, color: kGreen, size: 32))),
          gap8,
          const SizedBox(width: double.infinity, child: OutlineBtn('Get directions', icon: Icons.navigation_outlined)),
        ])),
        gap16,
        const AppCard(
            color: kTag,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              H3('Come prepared'),
              SizedBox(height: 8),
              Text('✓  Wear closed-toe shoes'),
              Text('✓  Bring a refillable water bottle'),
              Text('✓  Gloves & supplies are provided'),
            ])),
      ]);

  Widget _overview(Event e, bool wide) {
    final main = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Photo(h: 220, icon: Icons.park, url: e.coverUrl),
      gap16,
      Text(e.description.isEmpty ? 'No description yet.' : e.description, style: const TextStyle(color: kMuted)),
      gap24,
      VolunteerList(event: e),
    ]);
    if (!wide) return Column(children: [main, gap16, _essentials(e)]);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 2, child: main),
      const SizedBox(width: 24),
      Expanded(child: _essentials(e)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EventsProvider>().byId(widget.eventId);
    final taskCount = context.select<TasksProvider, int>((p) => p.forEvent(widget.eventId).length);
    if (e == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyView(text: 'This event no longer exists.'));
    }
    final wide = isWide(context);
    final tabs = ['Overview', 'Tasks $taskCount', 'Activity', 'Files'];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Events  ›  Event details', style: TextStyle(fontSize: 14, color: kMuted)),
      ),
      body: PageBody(children: [
        Wrap(spacing: 8, children: [Tag(e.category), if (e.isDraft) const Tag('Draft', bg: Color(0xFFF6EBCB), fg: Color(0xFF7A5B12)) else const Tag('• Check-in open')]),
        gap8,
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 12, children: [
          H1(e.title),
          Row(mainAxisSize: MainAxisSize.min, children: [
            OutlineBtn('Share', icon: Icons.share_outlined, onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sharing will be added later')))),
            const SizedBox(width: 8),
            GreenButton('Edit event', icon: Icons.edit_outlined, onTap: () => _edit(e)),
          ]),
        ]),
        gap16,
        Row(children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
                child: InkWell(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _tab == i ? kGreen : kLine, width: _tab == i ? 2 : 1))),
                        child: Text(tabs[i], style: TextStyle(fontWeight: FontWeight.w600, color: _tab == i ? kDark : kMuted))))),
        ]),
        gap16,
        if (_tab == 0) _overview(e, wide),
        if (_tab == 1) TasksBoard(eventId: e.id),
        if (_tab > 1) const EmptyView(text: 'Coming soon.'),
      ]),
    );
  }
}
