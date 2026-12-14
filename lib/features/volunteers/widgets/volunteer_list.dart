import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../events/data/event.dart';
import '../data/volunteer.dart';
import '../state/volunteers_provider.dart';
import '../volunteer_page.dart';
import 'invite_volunteer_dialog.dart';

/// Список волонтерів заходу з пошуком і запрошенням.
class VolunteerList extends StatefulWidget {
  final Event event;
  const VolunteerList({super.key, required this.event});
  @override
  State<VolunteerList> createState() => _VolunteerListState();
}

class _VolunteerListState extends State<VolunteerList> {
  String _q = ''; // ефемерний стан: текст пошуку

  Tag _statusTag(String s) => Tag(s, bg: s == 'Attended' ? const Color(0xFFE3ECF6) : kTag, fg: s == 'Attended' ? const Color(0xFF2B5C8A) : kGreen);

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Consumer<VolunteersProvider>(builder: (context, p, _) {
      if (p.loading && p.all.isEmpty) return const LoadingView();
      final all = p.forEvent(e.id);
      final rows = all.where((v) => '${v.name} ${v.email}'.toLowerCase().contains(_q.toLowerCase())).toList();
      final confirmed = all.where((v) => v.status == 'Confirmed').length;
      final attended = all.where((v) => v.status == 'Attended').length;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const H3('Volunteers'),
          const SizedBox(width: 8),
          Flexible(child: Muted('${e.registered} of ${e.capacity} spots filled')),
          const Spacer(),
          TextButton(
              onPressed: () => showDialog<bool>(context: context, builder: (_) => InviteVolunteerDialog(event: e)),
              child: const Text('Invite volunteers +', style: TextStyle(fontWeight: FontWeight.w700))),
        ]),
        Align(alignment: Alignment.centerRight, child: Text('${e.spotsLeft} spots available', style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.w600))),
        gap8,
        ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(4)),
            child: LinearProgressIndicator(value: e.capacity == 0 ? 0 : e.registered / e.capacity, minHeight: 6, color: kGreen, backgroundColor: kTag)),
        gap8,
        Wrap(spacing: 8, children: [Tag('$confirmed Confirmed'), Tag('$attended Attended', bg: const Color(0xFFE3ECF6), fg: const Color(0xFF2B5C8A))]),
        gap8,
        TextField(onChanged: (v) => setState(() => _q = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Find a volunteer')),
        gap8,
        if (rows.isEmpty)
          const EmptyView(text: 'No volunteers found.')
        else
          AppCard(
              pad: EdgeInsets.zero,
              child: Column(children: [
                for (final v in rows)
                  ListTile(
                    onTap: () => Navigator.push(context, MaterialPageRoute(settings: const RouteSettings(name: 'volunteer_details'), builder: (_) => VolunteerPage(volunteerId: v.id))),
                    leading: Avatar(v.initials),
                    title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text('${v.email}\n${v.role}', style: const TextStyle(fontSize: 12)),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (s) => p.update(v.copyWith(status: s)),
                      itemBuilder: (_) => [for (final s in kStatuses) PopupMenuItem(value: s, child: Text('Mark as $s'))],
                      child: Row(mainAxisSize: MainAxisSize.min, children: [_statusTag(v.status), const Icon(Icons.more_horiz, size: 18)]),
                    ),
                  ),
              ])),
        gap8,
        Muted('Showing ${rows.length} of ${e.registered} volunteers'),
      ]);
    });
  }
}
