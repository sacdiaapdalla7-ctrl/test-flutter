import 'package:flutter/material.dart';

import '../models.dart';

class BookingDialog extends StatefulWidget {
  const BookingDialog({
    super.key,
    required this.service,
    required this.customerName,
    required this.customerEmail,
  });

  final BeautyService service;
  final String customerName;
  final String? customerEmail;

  @override
  State<BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<BookingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      BeautyBooking(
        id: 'booking-${DateTime.now().microsecondsSinceEpoch}',
        customer: widget.customerName,
        service: widget.service.name,
        date: _dateController.text.trim(),
        time: _timeController.text.trim(),
        customerEmail: widget.customerEmail,
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (selected == null) return;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    _dateController.text = '${months[selected.month - 1]} ${selected.day}, ${selected.year}';
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null) _timeController.text = selected.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Book ${widget.service.name}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${widget.service.duration} · \$${widget.service.price}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('booking-date'),
                controller: _dateController,
                decoration: InputDecoration(
                  labelText: 'Appointment date',
                  hintText: 'e.g. Dec 18, 2026',
                  suffixIcon: IconButton(
                    tooltip: 'Choose date',
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter an appointment date.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('booking-time'),
                controller: _timeController,
                decoration: InputDecoration(
                  labelText: 'Appointment time',
                  hintText: 'e.g. 3:30 PM',
                  suffixIcon: IconButton(
                    tooltip: 'Choose time',
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_outlined),
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter an appointment time.'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Confirm booking')),
      ],
    );
  }
}
