import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../volunteers/state/volunteers_provider.dart';
import 'data/task.dart';
import 'state/tasks_provider.dart';

/// Створення (task == null), перегляд і редагування завдання.
class TaskFormPage extends StatefulWidget {
  final String eventId;
  final Task? task;
  final TaskStatus initialStatus;
  const TaskFormPage({super.key, required this.eventId, this.task, this.initialStatus = TaskStatus.todo});
  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final _desc = TextEditingController(text: widget.task?.description ?? '');
  late String _category = widget.task?.category ?? kTaskCategories.first;
  late TaskStatus _status = widget.task?.status ?? widget.initialStatus;
  late DateTime _due = widget.task?.due ?? DateTime.now().add(const Duration(days: 1));
  late final Set<String> _assignees = {...?widget.task?.assignees};

  bool get _editing => widget.task != null;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final d = await showDatePicker(context: context, initialDate: _due, firstDate: DateTime(2025), lastDate: DateTime(2030));
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_due));
    setState(() => _due = DateTime(d.year, d.month, d.day, t?.hour ?? _due.hour, t?.minute ?? _due.minute));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final base = widget.task;
    final task = Task(
      id: base?.id ?? '',
      eventId: widget.eventId,
      category: _category,
      title: _title.text.trim(),
      description: _desc.text.trim(),
      due: _due,
      assignees: _assignees.toList(),
      comments: base?.comments ?? 0,
      status: _status,
      urgent: base?.urgent ?? false,
    );
    final p = context.read<TasksProvider>();
    final ok = await p.save(task);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? (_editing ? 'Task updated' : 'Task created') : p.error ?? 'Error')));
    if (ok) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await context.read<TasksProvider>().remove(widget.task!.id);
    if (ok && mounted) Navigator.pop(context);
  }

  Widget _l(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, color: kDark)));

  @override
  Widget build(BuildContext context) {
    final saving = context.select<TasksProvider, bool>((p) => p.saving);
    final people = context.watch<VolunteersProvider>().forEvent(widget.eventId);
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: Text(_editing ? 'Tasks  ›  Edit task' : 'Tasks  ›  New task', style: const TextStyle(fontSize: 14, color: kMuted))),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: PageBody(children: [
          H1(_editing ? 'Edit task' : 'Add task'),
          gap16,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _l('Task title'),
              TextFormField(controller: _title, decoration: const InputDecoration(hintText: 'e.g. Set up refreshment station'), validator: (v) => Validators.required(v, 'Title')),
              _l('Description'),
              TextFormField(controller: _desc, maxLines: 3, decoration: const InputDecoration(hintText: 'What needs to be done?')),
              _l('Category'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: [for (final c in kTaskCategories) DropdownMenuItem(value: c, child: Text(c))],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              _l('Status'),
              DropdownButtonFormField<TaskStatus>(
                initialValue: _status,
                items: [for (final s in TaskStatus.values) DropdownMenuItem(value: s, child: Text(s.label))],
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
              _l('Deadline'),
              InkWell(
                  onTap: _pickDue,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today_outlined, size: 18)), child: Text(Fmt.dateTimeShort(_due)))),
              _l('Assignees'),
              if (people.isEmpty)
                const Muted('No volunteers in this event yet.')
              else
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final v in people)
                    FilterChip(
                      label: Text(v.name),
                      selected: _assignees.contains(v.name),
                      selectedColor: kTag,
                      onSelected: (on) => setState(() => on ? _assignees.add(v.name) : _assignees.remove(v.name)),
                    ),
                ]),
            ])),
          ),
          gap16,
          Wrap(spacing: 12, runSpacing: 12, children: [
            GreenButton(_editing ? 'Save changes' : 'Create task', icon: Icons.check, loading: saving, onTap: _save),
            if (_editing) OutlineBtn('Delete task', icon: Icons.delete_outline, onTap: saving ? null : _delete),
          ]),
          gap24,
        ]),
      ),
    );
  }
}
