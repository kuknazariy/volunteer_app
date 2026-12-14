import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import 'data/volunteer.dart';
import 'state/volunteers_provider.dart';

/// Перегляд та редагування волонтера (роль, статус) або видалення.
class VolunteerPage extends StatefulWidget {
  final String volunteerId;
  const VolunteerPage({super.key, required this.volunteerId});
  @override
  State<VolunteerPage> createState() => _VolunteerPageState();
}

class _VolunteerPageState extends State<VolunteerPage> {
  String? _role;
  String? _status;

  Future<void> _save(Volunteer v) async {
    final p = context.read<VolunteersProvider>();
    final ok = await p.update(v.copyWith(role: _role ?? v.role, status: _status ?? v.status));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Volunteer updated' : p.error ?? 'Error')));
    if (ok) Navigator.pop(context);
  }

  Future<void> _remove(Volunteer v) async {
    final ok = await context.read<VolunteersProvider>().remove(v.id);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final v = context.watch<VolunteersProvider>().byId(widget.volunteerId);
    if (v == null) return Scaffold(appBar: AppBar(), body: const EmptyView(text: 'Volunteer not found.'));
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, surfaceTintColor: Colors.white, title: const Text('Volunteers  ›  Details', style: TextStyle(fontSize: 14, color: kMuted))),
      body: PageBody(children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Avatar(v.initials, r: 36)),
            gap16,
            Center(child: Text(v.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kDark))),
            Center(child: Muted(v.email)),
            gap24,
            DropdownButtonFormField<String>(
              initialValue: _role ?? v.role,
              decoration: const InputDecoration(labelText: 'Role'),
              items: [for (final r in kRoles) DropdownMenuItem(value: r, child: Text(r))],
              onChanged: (x) => setState(() => _role = x),
            ),
            gap16,
            DropdownButtonFormField<String>(
              initialValue: _status ?? v.status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [for (final s in kStatuses) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (x) => setState(() => _status = x),
            ),
            gap24,
            Wrap(spacing: 12, runSpacing: 12, children: [
              GreenButton('Save changes', icon: Icons.check, onTap: () => _save(v)),
              OutlineBtn('Remove', icon: Icons.person_remove_outlined, onTap: () => _remove(v)),
            ]),
          ])),
        ),
      ]),
    );
  }
}
