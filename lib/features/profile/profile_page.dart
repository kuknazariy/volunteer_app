import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/error_reporter.dart';
import '../../core/widgets/widgets.dart';
import '../auth/data/app_user.dart';
import '../auth/state/auth_notifier.dart';
import 'widgets/change_password_dialog.dart';
import 'state/settings_notifier.dart';
import 'widgets/edit_profile_dialog.dart';

class ProfilePage extends StatefulWidget {
  final AppUser user;
  const ProfilePage({super.key, required this.user});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _editProfile() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => EditProfileDialog(user: widget.user));
    if (ok == true && mounted) _snack('Profile updated');
  }

  Future<void> _changePassword() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const ChangePasswordDialog());
    if (ok == true && mounted) _snack('Password updated');
  }

  Future<void> _signOut() async {
    await context.read<AuthNotifier>().signOut(); // AuthGate повертає екран входу
  }

  Future<void> _testError() async {
    await ErrorReporter.sendTestError();
    if (mounted) _snack('Test error sent to Sentry');
  }

  Widget _field(String l, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l, style: const TextStyle(fontSize: 12, color: kMuted)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.w600, color: kDark)),
      ]));

  Widget _toggle(String t, String s, bool v, ValueChanged<bool> f) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: v,
      onChanged: f,
      activeThumbColor: Colors.white,
      activeTrackColor: kGreen,
      title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(s, style: const TextStyle(fontSize: 12)));

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final settings = context.watch<SettingsNotifier>(); // зберігається в SharedPreferences
    final left = Column(children: [
      AppCard(
          pad: const EdgeInsets.all(20),
          child: Column(children: [
            Stack(alignment: Alignment.bottomRight, children: [
              UserAvatar(initials: u.initials, photoUrl: u.photoUrl, r: 44),
              CircleAvatar(
                  radius: 14,
                  backgroundColor: kGreen,
                  child: IconButton(padding: EdgeInsets.zero, iconSize: 14, color: Colors.white, icon: const Icon(Icons.photo_camera_outlined), onPressed: _editProfile)),
            ]),
            gap8,
            Text(u.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kDark)),
            const Tag('Event organizer'),
            gap8,
            Muted(u.email),
            const Divider(height: 28),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              Column(children: [Text('0', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kDark)), Text('Events organized', style: TextStyle(fontSize: 11, color: kMuted))]),
              Column(children: [Text('0', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kDark)), Text('Volunteer hours', style: TextStyle(fontSize: 11, color: kMuted))]),
            ]),
          ])),
      gap16,
      const AppCard(
          color: kDark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR NEXT GOOD THING', style: TextStyle(fontSize: 10, color: Colors.white70)),
            SizedBox(height: 6),
            Text('Riverside Community Cleanup', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            SizedBox(height: 4),
            Text('Today · 9:00 AM · Waterfront Park', style: TextStyle(color: Colors.white70, fontSize: 12)),
            SizedBox(height: 8),
            Text('View event →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ])),
    ]);

    final right = Column(children: [
      AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const H3('Personal information'),
          const Spacer(),
          Tag(u.emailVerified ? '✓ Email verified' : 'Email not verified', bg: Colors.white),
        ]),
        gap16,
        _field('Full name', u.name),
        _field('Email address', u.email),
        _field('Phone number', 'Not provided yet'),
        _field('Location', 'Not provided yet'),
      ])),
      gap16,
      AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const H3('Account security'),
        gap16,
        const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
        const Muted('Sign-in method: email and password'),
        gap8,
        SizedBox(width: double.infinity, child: OutlineBtn('Change password', icon: Icons.key_outlined, onTap: _changePassword)),
        const Divider(height: 28),
        const Text('Two-step verification', style: TextStyle(fontWeight: FontWeight.w600)),
        const Muted('Not enabled yet.'),
      ])),
      gap16,
      AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const H3('Keep me in the loop'),
        _toggle('Event reminders', 'A friendly heads-up before your next event.', settings.eventReminders, settings.setEventReminders),
        _toggle('Task updates', 'Changes to deadlines, assignments, and team comments.', settings.taskUpdates, settings.setTaskUpdates),
        _toggle('Community newsletter', 'Local stories, new opportunities, and a little inspiration.', settings.newsletter, settings.setNewsletter),
      ])),
      gap16,
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
        const Muted('Your profile is only visible to your volunteer community.'),
        Row(mainAxisSize: MainAxisSize.min, children: [
          TextButton(onPressed: _testError, child: const Text('Send test error')),
          TextButton.icon(onPressed: _signOut, icon: const Icon(Icons.logout, size: 16), label: const Text('Sign out')),
        ]),
      ]),
    ]);

    return PageBody(children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 12, children: [
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [H1('My profile'), Muted('Your community starts with you. Keep your details up to date.')]),
        GreenButton('Edit profile', icon: Icons.edit_outlined, onTap: _editProfile),
      ]),
      gap24,
      // Картки профілю на всю ширину, а під ними - деталі профілю
      left,
      gap16,
      right,
    ]);
  }
}
