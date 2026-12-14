import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../events/data/event.dart';
import '../../events/state/events_provider.dart';
import '../data/volunteer.dart';
import '../state/volunteers_provider.dart';

/// Запрошення волонтера на захід.
class InviteVolunteerDialog extends StatefulWidget {
  final Event event;
  const InviteVolunteerDialog({super.key, required this.event});
  @override
  State<InviteVolunteerDialog> createState() => _InviteVolunteerDialogState();
}

class _InviteVolunteerDialogState extends State<InviteVolunteerDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _role = 'Volunteer';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    if (_busy || !_form.currentState!.validate()) return;
    final events = context.read<EventsProvider>();
    final volunteers = context.read<VolunteersProvider>();
    if (widget.event.spotsLeft <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No spots available')));
      return;
    }
    setState(() => _busy = true);
    final ok = await volunteers.invite(Volunteer(id: '', eventId: widget.event.id, name: _name.text.trim(), email: _email.text.trim(), role: _role));
    if (ok) await events.save(widget.event.copyWith(registered: widget.event.registered + 1));
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Invite volunteer'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name'), validator: Validators.name),
              gap16,
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email'), validator: Validators.email),
              gap16,
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [for (final r in kRoles) DropdownMenuItem(value: r, child: Text(r))],
                onChanged: (v) => setState(() => _role = v ?? _role),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          GreenButton('Invite', loading: _busy, onTap: _invite),
        ],
      );
}
