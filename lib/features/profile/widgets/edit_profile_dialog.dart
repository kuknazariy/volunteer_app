import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/data/storage_repository.dart';
import '../../../core/state/upload_notifier.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/data/app_user.dart';
import '../state/profile_notifier.dart';

/// Готові зображення з HTTPS-посиланнями; власне фото завантажується у хмарне сховище.
const kPresetAvatars = [
  'https://randomuser.me/api/portraits/women/44.jpg',
  'https://randomuser.me/api/portraits/men/32.jpg',
  'https://randomuser.me/api/portraits/women/68.jpg',
  'https://randomuser.me/api/portraits/men/75.jpg',
  'https://randomuser.me/api/portraits/women/12.jpg',
  'https://randomuser.me/api/portraits/men/46.jpg',
];

class EditProfileDialog extends StatefulWidget {
  final AppUser user;
  const EditProfileDialog({super.key, required this.user});
  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.displayName ?? '');
  late final _url = TextEditingController(text: widget.user.photoUrl ?? '');

  late final UploadNotifier _upload;

  @override
  void initState() {
    super.initState();
    context.read<ProfileNotifier>().reset();
    _upload = UploadNotifier(context.read<StorageRepository>())..addListener(_onUpload);
  }

  void _onUpload() {
    if (_upload.status == UploadStatus.success && _upload.url != null) _url.text = _upload.url!;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _upload.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<ProfileNotifier>().updateProfile(name: _name.text, photoUrl: _url.text.trim());
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileNotifier>();
    final loading = profile.loading;
    final preview = _url.text.trim();
    final validPreview = Validators.httpsUrl(preview) == null && preview.isNotEmpty;
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextFormField(controller: _name, enabled: !loading, decoration: const InputDecoration(labelText: 'Full name'), validator: Validators.name),
              gap16,
              const Text('Choose an avatar', style: TextStyle(fontWeight: FontWeight.w600)),
              gap8,
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final u in kPresetAvatars)
                  GestureDetector(
                    onTap: loading ? null : () => setState(() => _url.text = u),
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: _url.text == u ? kGreen : kLine,
                      child: CircleAvatar(radius: 24, backgroundImage: NetworkImage(u), onBackgroundImageError: (_, __) {}),
                    ),
                  ),
              ]),
              gap8,
              OutlineBtn(_upload.uploading ? 'Uploading…' : 'Upload from device',
                  icon: Icons.upload_outlined, onTap: loading || _upload.uploading ? null : () => _upload.pickAndUpload('avatars/${widget.user.uid}')),
              if (_upload.error != null) Text(_upload.error!, style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12)),
              gap16,
              TextFormField(
                controller: _url,
                enabled: !loading,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Or paste an https:// image link'),
                validator: Validators.httpsUrl,
              ),
              if (validPreview) ...[
                gap8,
                Center(child: CircleAvatar(radius: 36, backgroundColor: kTag, backgroundImage: NetworkImage(preview), onBackgroundImageError: (_, __) {})),
              ],
              if (profile.error != null) ...[
                gap8,
                Text(profile.error!, style: const TextStyle(color: Color(0xFFB3261E))),
              ],
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        GreenButton('Save', loading: loading, onTap: _save),
      ],
    );
  }
}
