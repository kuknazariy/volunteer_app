import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/storage_repository.dart';
import '../../core/state/upload_notifier.dart';
import '../auth/state/auth_notifier.dart';
import 'state/event_editor_notifier.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'data/event.dart';
import 'state/events_provider.dart';

/// Створення (event == null) та редагування заходу.
class EventFormPage extends StatefulWidget {
  final Event? event;
  const EventFormPage({super.key, this.event});
  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _location = TextEditingController(text: widget.event?.location ?? '');
  late final _description = TextEditingController(text: widget.event?.description ?? '');
  late final _capacity = TextEditingController(text: '${widget.event?.capacity ?? 30}');
  late String _category = widget.event?.category ?? kCategories.first;
  late DateTime _date = widget.event?.start ?? DateTime.now().add(const Duration(days: 1));
  late TimeOfDay _from = widget.event == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(widget.event!.start);
  late TimeOfDay _to = widget.event == null ? const TimeOfDay(hour: 13, minute: 0) : TimeOfDay.fromDateTime(widget.event!.end);
  String? _timeError;
  late final EventEditorNotifier _editor;
  late final UploadNotifier _upload;

  @override
  void initState() {
    super.initState();
    _editor = EventEditorNotifier(context.read<EventsProvider>());
    _upload = UploadNotifier(context.read<StorageRepository>())..setInitial(widget.event?.coverUrl);
  }

  bool get _editing => widget.event != null;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    _capacity.dispose();
    _editor.dispose();
    _upload.dispose();
    super.dispose();
  }

  Widget _l(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, color: kDark)));

  Widget _pick(String text, IconData icon, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(decoration: InputDecoration(suffixIcon: Icon(icon, size: 18)), child: Text(text)));

  Future<void> _pickDate() async {
    final r = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2025), lastDate: DateTime(2030));
    if (r != null) setState(() => _date = r);
  }

  Future<void> _pickTime(bool from) async {
    final r = await showTimePicker(context: context, initialTime: from ? _from : _to);
    if (r != null) setState(() => from ? _from = r : _to = r);
  }

  DateTime _at(TimeOfDay t) => DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  Future<void> _save({required bool draft}) async {
    if (!draft && !_form.currentState!.validate()) return;
    if (draft && _title.text.trim().isEmpty) {
      _form.currentState!.validate();
      return;
    }
    if (!_at(_to).isAfter(_at(_from))) {
      setState(() => _timeError = 'End time must be after start time');
      return;
    }
    setState(() => _timeError = null);
    final base = widget.event;
    final event = Event(
      id: base?.id ?? '',
      title: _title.text.trim(),
      category: _category,
      start: _at(_from),
      end: _at(_to),
      location: _location.text.trim(),
      description: _description.text.trim(),
      registered: base?.registered ?? 0,
      capacity: int.tryParse(_capacity.text) ?? 30,
      isDraft: draft,
      organizerId: base?.organizerId.isNotEmpty == true ? base!.organizerId : (context.read<AuthNotifier>().user?.uid ?? ''),
      coverUrl: _upload.url,
    );
    final ok = await _editor.submit(event);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? (draft ? 'Saved as draft' : (_editing ? 'Event updated' : 'Event published')) : _editor.error ?? 'Error')));
    if (ok) Navigator.pop(context);
  }

  Widget _coverPicker() {
    final uid = context.read<AuthNotifier>().user?.uid ?? 'anonymous';
    final hasImage = _upload.preview != null || (_upload.url ?? '').isNotEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _upload.uploading ? null : () => _upload.pickAndUpload('covers/$uid'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: kLine, width: 1.5)),
        child: Column(children: [
          if (_upload.preview != null)
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_upload.preview!, height: 140, width: double.infinity, fit: BoxFit.cover))
          else if ((_upload.url ?? '').isNotEmpty)
            Photo(h: 140, url: _upload.url)
          else
            const Icon(Icons.upload_outlined, color: kMuted),
          const SizedBox(height: 8),
          if (_upload.uploading) const LinearProgressIndicator(),
          Text(hasImage ? 'Change cover photo' : 'Add your cover photo', style: const TextStyle(fontWeight: FontWeight.w700)),
          Muted(_upload.error ?? (_upload.status == UploadStatus.success ? 'Uploaded to cloud storage' : 'PNG, JPG or WEBP · Max 10 MB')),
        ]),
      ),
    );
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('Delete event?'),
              content: const Text('This action cannot be undone.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Color(0xFFB3261E)))),
              ],
            ));
    if (confirm != true || !mounted) return;
    final ok = await _editor.delete(widget.event!.id);
    if (ok && mounted) {
      Navigator.popUntil(context, (r) => r.isFirst); // повернення до списку
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final dateRow = wide
        ? Row(children: [
            Expanded(flex: 2, child: _pick(Fmt.dateDots(_date), Icons.calendar_today_outlined, _pickDate)),
            const SizedBox(width: 12),
            Expanded(child: _pick(_from.format(context), Icons.access_time, () => _pickTime(true))),
            const SizedBox(width: 12),
            Expanded(child: _pick(_to.format(context), Icons.access_time, () => _pickTime(false))),
          ])
        : Column(children: [
            _pick(Fmt.dateDots(_date), Icons.calendar_today_outlined, _pickDate),
            gap8,
            Row(children: [
              Expanded(child: _pick(_from.format(context), Icons.access_time, () => _pickTime(true))),
              const SizedBox(width: 12),
              Expanded(child: _pick(_to.format(context), Icons.access_time, () => _pickTime(false))),
            ]),
          ]);

    return ListenableBuilder(
        listenable: Listenable.merge([_editor, _upload]),
        builder: (context, _) => _scaffold(context, dateRow));
  }

  Widget _scaffold(BuildContext context, Widget dateRow) {
    final saving = _editor.saving || _upload.uploading;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(_editing ? 'Events  ›  Edit event' : 'Events  ›  Create new event', style: const TextStyle(fontSize: 14, color: kMuted)),
      ),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: PageBody(children: [
          H1(_editing ? 'Edit event' : 'Create new event'),
          gap8,
          const Muted('Fill in the details below to publish a volunteer event.'),
          gap16,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _l('Event title'),
              TextFormField(controller: _title, decoration: const InputDecoration(hintText: 'e.g. Riverside Community Cleanup'), validator: (v) => Validators.required(v, 'Title')),
              _l('Category'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(),
                items: [for (final c in kCategories) DropdownMenuItem(value: c, child: Text(c))],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              _l('Date & time'),
              dateRow,
              Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_timeError ?? 'Start time → End time', style: TextStyle(fontSize: 12, color: _timeError == null ? kMuted : const Color(0xFFB3261E)))),
              _l('Location / address'),
              TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(hintText: 'Tom McCall Waterfront Park, Portland, OR', prefixIcon: Icon(Icons.place_outlined)),
                  validator: (v) => Validators.required(v, 'Location')),
              _l('Volunteer spots'),
              TextFormField(
                controller: _capacity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '30'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1) return 'Enter a number from 1';
                  if (_editing && n < widget.event!.registered) return 'Cannot be less than registered (${widget.event!.registered})';
                  return null;
                },
              ),
              _l('Event description'),
              TextFormField(controller: _description, maxLines: 4, decoration: const InputDecoration(hintText: 'Describe the event goals, what volunteers should bring, what to expect…')),
              _l('Cover photo'),
              _coverPicker(),
            ])),
          ),
          gap16,
          Wrap(spacing: 12, runSpacing: 12, children: [
            GreenButton(_editing ? 'Save changes' : 'Publish event', icon: Icons.arrow_forward, loading: saving, onTap: () => _save(draft: false)),
            OutlineBtn('Save as draft', onTap: saving ? null : () => _save(draft: true)),
            if (_editing) OutlineBtn('Delete event', icon: Icons.delete_outline, onTap: saving ? null : _delete),
          ]),
          gap24,
        ]),
      ),
    );
  }
}
