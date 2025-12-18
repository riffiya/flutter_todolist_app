import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/notifications.dart';
import 'package:todo_app/providers/todo_list.dart';

class CreateTodo extends ConsumerStatefulWidget {
  final DateTime? selectedDay;
  final bool isEdit;
  final Todo? todo;
  const CreateTodo(
      {super.key, this.selectedDay, this.isEdit = false, this.todo});

  @override
  ConsumerState<CreateTodo> createState() => _CreateTodoState();
}

class _CreateTodoState extends ConsumerState<CreateTodo> {
  final _formKey = GlobalKey<FormState>();
  late String title;
  // =========================
  // DATA FORM deskripsi task
  late String description; 
  // =========================

  late bool remindMe;

  // =========================
  // NEW: simpan jam deadline
  TimeOfDay? selectedTime;
  // =========================

  @override
  void initState() {
    title = widget.isEdit ? widget.todo!.title : '';

    // =========================
    // INIT DATA (CREATE / EDIT)
    description = widget.isEdit ? widget.todo!.description ?? '' : '';
    // =========================

    remindMe = widget.isEdit ? widget.todo!.isReminder : false;

    // =========================
    // NEW: isi jam saat EDIT
    if (widget.isEdit && widget.todo!.todoDate != null) {
      final date = widget.todo!.todoDate!.toLocal();
      selectedTime = TimeOfDay(hour: date.hour, minute: date.minute);
    }
    // =========================

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Dialog(
        insetPadding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        backgroundColor: Theme.of(context).colorScheme.surface.withAlpha(200),
        surfaceTintColor: Colors.transparent,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(
                  child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: TextFormField(
                        initialValue: title,
                        expands: true,
                        maxLines: null,
                        textAlignVertical: TextAlignVertical.center,
                        style: GoogleFonts.lora(
                            fontSize: 40.sp, fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Create a task...',
                          hintStyle: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(100),
                          ),
                        ),
                        autocorrect: false,
                        onChanged: (value) {
                          title = value;
                        },
                        validator: (value) {
                          if (value != null && value.length <= 4) {
                            return "Task title is too short.";
                          }
                          return null;
                        },
                      ))),

                      // =========================
                      // INPUT DESKRIPSI TASK
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: TextFormField(
                          initialValue: description,
                          maxLines: 3,
                          style: GoogleFonts.lora(fontSize: 16.sp),
                          decoration: InputDecoration(
                            hintText: 'Description (optional)',
                            filled: true,
                            fillColor: Theme.of(context)
                                .colorScheme
                                .surface
                                .withAlpha(80),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) => description = value,
                        ),
                      ),
                      Gap(20.h),
                      // =========================

                  // =========================
                  // NEW: pilih JAM deadline
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 18.w),
                    leading: const Icon(Icons.access_time),
                    title: Text(
                      selectedTime == null
                          ? 'Set deadline time'
                          : 'Deadline: ${selectedTime!.format(context)}',
                    ),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime ?? TimeOfDay.now(),
                      );
                      if (time != null) {
                        setState(() => selectedTime = time);
                      }
                    },
                  ),
                  // =========================


              SwitchListTile(
                value: remindMe,
                contentPadding: EdgeInsets.symmetric(horizontal: 18.w),
                onChanged: (bool newValue) {
                  setState(() {
                    remindMe = newValue;
                  });
                },
                title: const Text('Remind me'),
              ),
              Gap(50.h),
              Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Gap(16.w),
                    FilledButton(
                      onPressed: _handleSave,
                      child: const Text('Done'),
                    ),
                    Gap(30.w),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ]),
              Gap(70.h),
            ],
          ),
        ),
      ),
    );
  }

// =========================
  // NEW: gabungkan tanggal + jam
  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    ).toUtc();
  }
  // =========================

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final crudTodo = ref.read(todoListProvider.notifier);
      final notificationService = ref.read(notificationServiceProvider);

      // =========================
      // NEW: deadline final
      final deadline = selectedTime != null
          ? _combineDateAndTime(
              widget.isEdit
                  ? widget.todo!.todoDate!.toLocal()
                  : widget.selectedDay!,
              selectedTime!,
            )
          : (widget.isEdit
              ? widget.todo!.todoDate!
              : widget.selectedDay!.toUtc());
      // =========================

      if (widget.isEdit) {
        final todo = widget.todo!
          ..title = title
          //---NEW-----
          ..description = description
          //----------
          ..isReminder = remindMe;
        crudTodo.updateTaskItemToServer(todo);

        if (remindMe) {
          notificationService.showTaskNotification(todo);
        }
      } else {
        final todo = Todo(
            todoDate: widget.selectedDay!.toUtc(),
            createdAt: DateTime.now().toUtc(),
            title: title,
            //--------NEW------------
            description: description,
            //-----------------------
            isReminder: remindMe,
            isDone: false);
        crudTodo.putTaskItemsToServer(todo);

        if (remindMe) {
          notificationService.showTaskNotification(todo);
        }
      }
      Navigator.pop(context);
    }
  }
}
