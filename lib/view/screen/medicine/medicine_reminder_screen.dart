// ignore_for_file: unnecessary_type_check, use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dr_ai/core/cache/cache.dart';
import 'package:dr_ai/data/source/firebase/medicine_reminder_service.dart';
import 'package:flutter/material.dart';

class MedicineReminderScreen extends StatefulWidget {
  const MedicineReminderScreen({super.key});

  @override
  State<MedicineReminderScreen> createState() => _MedicineReminderScreenState();
}

class _MedicineReminderScreenState extends State<MedicineReminderScreen> {
  final TextEditingController _medicineController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  TimeOfDay? _selectedTime;

  String get _userId {
    final data = CacheData.getMapData(key: "userData");
    if (data is Map) {
      return (data["email"] ?? data["id"] ?? data["name"] ?? "guest")
          .toString();
    }
    return "guest";
  }

  @override
  void dispose() {
    _medicineController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _formatTime(int hour, int minute) {
    final time = TimeOfDay(hour: hour, minute: minute);
    return time.format(context);
  }

  Future<void> _saveMedicine() async {
    if (_medicineController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter medicine name")),
      );
      return;
    }

    if (_selectedTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select time")));
      return;
    }

    await MedicineReminderService.addMedicine(
      userId: _userId,
      medicineName: _medicineController.text.trim(),
      note: _noteController.text.trim(),
      hour: _selectedTime!.hour,
      minute: _selectedTime!.minute,
    );

    _medicineController.clear();
    _noteController.clear();

    setState(() {
      _selectedTime = null;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Medicine reminder saved")));
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(title: const Text("Medicine Reminder")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// Medicine Name
              TextField(
                controller: _medicineController,
                decoration: const InputDecoration(labelText: "Medicine Name"),
              ),

              const SizedBox(height: 12),

              /// Note
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: "Note"),
              ),

              const SizedBox(height: 12),

              /// Time Selector
              ///
              ///
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _selectedTime == null
                            ? "No time selected"
                            : "Selected: ${_selectedTime!.format(context)}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ElevatedButton(
                      onPressed: _pickTime,
                      child: const Text(
                        "Select Time",
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveMedicine,
                  child: const Text("Save Medicine"),
                ),
              ),

              const SizedBox(height: 20),

              /// Medicine List
              SizedBox(
                height: screenHeight * 0.45,
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: MedicineReminderService.getMedicines(_userId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text("No medicine reminders added yet"),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data();

                        final String medicineName = (data["medicineName"] ?? "")
                            .toString();

                        final String note = (data["note"] ?? "").toString();

                        final int hour = (data["hour"] ?? 0) as int;

                        final int minute = (data["minute"] ?? 0) as int;

                        final bool isEnabled =
                            (data["isEnabled"] ?? true) as bool;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(medicineName),
                            subtitle: Text(
                              note.isEmpty
                                  ? _formatTime(hour, minute)
                                  : "$note\n${_formatTime(hour, minute)}",
                            ),
                            isThreeLine: note.isNotEmpty,
                            trailing: SizedBox(
                              width: 100,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Transform.scale(
                                    scale: 0.8,
                                    child: Switch(
                                      value: isEnabled,
                                      onChanged: (value) async {
                                        await MedicineReminderService.toggleMedicine(
                                          docId: doc.id,
                                          value: value,
                                        );
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () async {
                                      await MedicineReminderService.deleteMedicine(
                                        doc.id,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
