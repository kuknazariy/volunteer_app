import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../state/profile_notifier.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});
  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProfileNotifier>().reset();
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<ProfileNotifier>().changePassword(newPassword: _new.text, currentPassword: _current.text);
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileNotifier>();
    final loading = p.loading;
    return AlertDialog(
      title: const Text('Change password'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (p.needReauth) ...[
                TextFormField(controller: _current, obscureText: true, enabled: !loading, decoration: const InputDecoration(labelText: 'Current password'), validator: Validators.loginPassword),
                gap16,
              ],
              TextFormField(controller: _new, obscureText: true, enabled: !loading, decoration: const InputDecoration(labelText: 'New password'), validator: Validators.newPassword),
              gap16,
              TextFormField(controller: _confirm, obscureText: true, enabled: !loading, decoration: const InputDecoration(labelText: 'Repeat new password'), validator: Validators.confirm(() => _new.text)),
              if (p.error != null) ...[
                gap8,
                Text(p.error!, style: const TextStyle(color: Color(0xFFB3261E))),
              ],
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        GreenButton('Update password', loading: loading, onTap: _submit),
      ],
    );
  }
}
