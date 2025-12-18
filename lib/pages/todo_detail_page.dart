import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_app/models/todo.dart';

class TodoDetailPage extends StatelessWidget {
  final Todo todo;

  const TodoDetailPage({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _item('Judul', todo.title),

                // =========================
                // Menampilkan deskripsi
                _item('Deskripsi', todo.description ?? '-'),

                //Menampilkan deadline tanggal
                 _item(
                  'Deadline Tanggal',
                  DateFormat('dd MMMM yyyy').format(todo.todoDate),
                ),

                //Menampilkan deadline jam
                _item(
                  'Deadline Jam',
                  DateFormat('HH:mm').format(todo.todoDate),
                ),
                // =========================

                // _item(
                //   'Tanggal Task',
                //   DateFormat('dd MMMM yyyy').format(todo.todoDate),
                // ),
               
                _item(
                  'Status',
                  todo.isDone ? 'Selesai' : 'Belum selesai',
                ),
                _item(
                  'Reminder',
                  todo.isReminder ? 'Aktif' : 'Tidak aktif',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
