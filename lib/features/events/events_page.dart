import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import 'data/event.dart';
import 'event_form_page.dart';
import 'event_page.dart';
import 'state/events_provider.dart';
import 'widgets/event_card.dart';

/// Вкладка Events: список усіх заходів із пошуком, фільтром і сортуванням.
class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  static const _sortLabels = {
    EventSort.dateAsc: 'Date: soonest first',
    EventSort.dateDesc: 'Date: latest first',
    EventSort.title: 'Title (A–Z)',
    EventSort.availability: 'Most spots available',
  };

  void _open(BuildContext context, String id) => Navigator.push(
      context,
      MaterialPageRoute(
          settings: const RouteSettings(name: 'event_details'), builder: (_) => EventPage(eventId: id)));

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Consumer<EventsProvider>(builder: (context, p, _) {
      if (p.loading && p.all.isEmpty) return const LoadingView();
      if (p.error != null && p.all.isEmpty) {
        return ErrorView(message: p.error!, onRetry: () => p.load(force: true));
      }
      final items = p.visible;

      Widget header = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 12, children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [H1('Events'), Muted('Browse, filter and manage volunteer events.')]),
          GreenButton('Add event', icon: Icons.add, onTap: () => Navigator.push(context, MaterialPageRoute(settings: const RouteSettings(name: 'create_event'), builder: (_) => const EventFormPage()))),
        ]),
        gap16,
        TextField(
            onChanged: p.setQuery,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name, cause, or location')),
        gap16,
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in ['All events', ...kCategories])
            ChoiceChip(
              label: Text(c),
              selected: p.category == c,
              selectedColor: kGreen,
              labelStyle: TextStyle(color: p.category == c ? Colors.white : kDark),
              showCheckmark: false,
              onSelected: (_) => p.setCategory(c),
            ),
        ]),
        gap16,
        Row(children: [
          Text('${items.length} events', style: const TextStyle(color: kMuted)),
          const Spacer(),
          DropdownButton<EventSort>(
            value: p.sort,
            underline: const SizedBox.shrink(),
            onChanged: (v) => v == null ? null : p.setSort(v),
            items: [for (final s in EventSort.values) DropdownMenuItem(value: s, child: Text(_sortLabels[s]!))],
          ),
        ]),
        gap8,
      ]);

      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: RefreshIndicator(
            onRefresh: () => p.load(force: true),
            child: ListView.builder(
              padding: EdgeInsets.all(wide ? 32 : 16),
              itemCount: items.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) return header;
                if (i == items.length + 1) {
                  return items.isEmpty ? const EmptyView(text: 'No events match your filters.') : const SizedBox(height: 40);
                }
                final e = items[i - 1];
                return EventCard(event: e, onTap: () => _open(context, e.id));
              },
            ),
          ),
        ),
      );
    });
  }
}
