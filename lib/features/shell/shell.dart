import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/services/analytics_service.dart';
import '../../core/widgets/widgets.dart';
import '../../core/services/seed_service.dart';
import '../auth/data/app_user.dart';
import '../events/state/events_provider.dart';
import '../volunteers/state/volunteers_provider.dart';
import '../events/events_page.dart';
import '../home/home_page.dart';
import '../impact/impact_page.dart';
import '../profile/profile_page.dart';
import '../tasks/state/tasks_provider.dart';
import '../tasks/tasks_page.dart';
import '../volunteers/volunteers_page.dart';

class Shell extends StatefulWidget {
  final AppUser user;
  const Shell({super.key, required this.user});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Дані читаються з Firestore лише після входу (правила вимагають автентифікації).
  Future<void> _loadData() async {
    final events = context.read<EventsProvider>();
    final tasks = context.read<TasksProvider>();
    final volunteers = context.read<VolunteersProvider>();
    try {
      await SeedService().seedIfEmpty(widget.user.uid);
    } catch (_) {/* демо-дані не критичні */}
    events.load(force: true);
    tasks.load(force: true);
    volunteers.load(force: true);
  }
  static const _items = [
    ('Home', Icons.home_outlined),
    ('Events', Icons.calendar_today_outlined),
    ('My tasks', Icons.check_box_outlined),
    ('Volunteers', Icons.people_outline),
    ('Impact', Icons.bar_chart_outlined),
    ('My profile', Icons.person_outline),
  ];
  // Нижня навігація (мобільна) містить 5 пунктів: Impact відкривається з головного екрана
  static const _mobile = [0, 1, 2, 3, 5];
  static const _mobileLabels = {0: 'Home', 1: 'Events', 2: 'Tasks', 3: 'People', 5: 'Profile'};

  void _select(int v) {
    setState(() => _i = v);
    AnalyticsService.logScreen(_items[v].$1);
  }

  void _openImpact() {
    if (isWide(context)) {
      _select(4);
    } else {
      Navigator.push(
          context,
          MaterialPageRoute(
              settings: const RouteSettings(name: 'impact'),
              builder: (_) => Scaffold(appBar: AppBar(title: const Text('Impact')), body: const ImpactPage())));
    }
  }

  Widget _page() {
    switch (_i) {
      case 0:
        return HomePage(userName: widget.user.firstName, onOpenEvents: () => _select(1), onOpenImpact: _openImpact);
      case 1:
        return const EventsPage();
      case 2:
        return const TasksPage();
      case 3:
        return const VolunteersPage();
      case 4:
        return const ImpactPage();
      default:
        return ProfilePage(user: widget.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    if (!isWide(context)) {
      final sel = _mobile.indexOf(_i);
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: Text(AppConfig.isDev ? 'Volunteer DEV' : 'Volunteer', style: const TextStyle(fontWeight: FontWeight.w800, color: kDark)),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
            Padding(padding: const EdgeInsets.only(right: 12), child: UserAvatar(initials: u.initials, photoUrl: u.photoUrl)),
          ],
        ),
        body: _page(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: sel < 0 ? 0 : sel,
          backgroundColor: Colors.white,
          indicatorColor: kTag,
          onDestinationSelected: (v) => _select(_mobile[v]),
          destinations: [for (final i in _mobile) NavigationDestination(icon: Icon(_items[i].$2), label: _mobileLabels[i]!)],
        ),
      );
    }
    final open = context.select<TasksProvider, int>((p) => p.openCount);
    return Scaffold(
      body: Row(children: [
        Container(
          width: 240,
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.favorite_border, color: Colors.white, size: 20)),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppConfig.isDev ? 'Volunteer DEV' : 'Volunteer', style: const TextStyle(fontWeight: FontWeight.w800, color: kDark)),
                const Text('EVENT ORGANIZER', style: TextStyle(fontSize: 9, color: kMuted)),
              ]),
            ]),
            const SizedBox(height: 28),
            for (var n = 0; n < _items.length; n++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  selected: _i == n,
                  selectedTileColor: kTag,
                  selectedColor: kDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  leading: Icon(_items[n].$2, size: 20),
                  title: Text(_items[n].$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  trailing: n == 2 && open > 0 ? Tag('$open') : null,
                  onTap: () => _select(n),
                ),
              ),
            const Spacer(),
            Row(children: [
              UserAvatar(initials: u.initials, photoUrl: u.photoUrl),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const Text('Event organizer', style: TextStyle(fontSize: 11, color: kMuted)),
              ])),
            ]),
          ]),
        ),
        const VerticalDivider(width: 1, color: kLine),
        Expanded(
            child: Column(children: [
          Container(
            height: 56,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(children: [
              Text('Portland community  ›  ${_items[_i].$1}', style: const TextStyle(color: kMuted)),
              const Spacer(),
              const Icon(Icons.notifications_none, color: kMuted),
              const SizedBox(width: 12),
              UserAvatar(initials: u.initials, photoUrl: u.photoUrl, r: 16),
            ]),
          ),
          Expanded(child: _page()),
        ])),
      ]),
    );
  }
}
