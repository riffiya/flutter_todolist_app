import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/providers/todo_list.dart';

class TodoEditPage extends ConsumerStatefulWidget {
  final Todo todo;

  const TodoEditPage({super.key, required this.todo});

  @override
  ConsumerState<TodoEditPage> createState() => _TodoEditPageState();
}

class _TodoEditPageState extends ConsumerState<TodoEditPage> {
  late TextEditingController _titleController;
  // =========================
  //Controller deskripsi
  late TextEditingController _descController;
  //Controller deadline
  late TimeOfDay _selectedTime;
  // =========================

  late DateTime _selectedDate;
  late bool _isReminder;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo.title);
     // =========================
    //Inisialisasi deskripsi
    _descController = TextEditingController(text: widget.todo.description ?? '');
    // inisialisasi jam dari todoDate
    _selectedTime = TimeOfDay(
      hour: widget.todo.todoDate.hour,
      minute: widget.todo.todoDate.minute,
    );
     // =========================
    _selectedDate = widget.todo.todoDate;
    _isReminder = widget.todo.isReminder;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveEdit() async {
     // =========================
     // MODIFIKASI: gabungkan tanggal dan jam
    final updatedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
     // =========================

    widget.todo.title = _titleController.text;
    // =========================
    //simpan deskripsi
    widget.todo.description = _descController.text;
    //simpan tanggal dan jam
    widget.todo.todoDate = updatedDateTime;
    // =========================

    //widget.todo.todoDate = _selectedDate;
    widget.todo.isReminder = _isReminder;

    await ref
        .read(todoListProvider.notifier)
        .updateTaskItemToServer(widget.todo);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Task',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // =========================
            //field deskripsi
            TextField(
              controller: _descController, // MODIFIKASI: tambahkan field deskripsi
              decoration: const InputDecoration(
                labelText: 'Deskripsi Task',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // =========================

            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('dd MMM yyyy').format(_selectedDate),
                  ),
                ),
                TextButton(
                  child: const Text('Pilih Tanggal'),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() => _selectedDate = date);
                    }
                  },
                ),
              ],
            ),

            // =========================
            // Pilih jam (deadline)
            Row(
              children: [
                Expanded(child: Text(_selectedTime.format(context))), // MODIFIKASI: tampilkan jam
                TextButton(
                  child: const Text('Pilih Jam'),
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _selectedTime,
                    );
                    if (time != null) {
                      setState(() => _selectedTime = time);
                    }
                  },
                ),
              ],
            ),
            // =========================
            
            SwitchListTile(
              title: const Text('Aktifkan Reminder'),
              value: _isReminder,
              onChanged: (value) {
                setState(() => _isReminder = value);
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveEdit,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
