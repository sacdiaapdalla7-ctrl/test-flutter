import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import 'dashboard_widgets.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({
    super.key,
    required this.tabIndex,
    required this.services,
    required this.bookings,
    required this.customers,
    required this.onAddService,
    required this.onUpdateService,
    required this.onRemoveService,
  });

  final int tabIndex;
  final List<BeautyService> services;
  final List<BeautyBooking> bookings;
  final List<String> customers;
  final ValueChanged<BeautyService> onAddService;
  final ValueChanged<BeautyService> onUpdateService;
  final ValueChanged<String> onRemoveService;

  @override
  Widget build(BuildContext context) {
    if (tabIndex == 1) {
      return DashboardScroll(
        children: [
          const PageHeading(
            eyebrow: 'OUR COMMUNITY',
            title: 'Customers',
            subtitle: 'The lovely people who make GlowBeauty.',
          ),
          ...customers.map(
            (customer) => ListTile(
              onTap: () => _showCustomerDetails(context, customer),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 4,
                horizontal: 4,
              ),
              leading: CircleAvatar(
                backgroundColor: blush,
                child: Text(
                  customer.substring(0, 1),
                  style: const TextStyle(
                    color: rose,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                customer,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('GlowBeauty customer'),
              trailing: const Icon(Icons.chevron_right, color: mutedInk),
            ),
          ),
        ],
      );
    }

    if (tabIndex == 2) {
      return DashboardScroll(
        children: [
          PageHeading(
            eyebrow: 'THE GLOW MENU',
            title: 'Manage services',
            subtitle: '${services.length} services available to book.',
            trailing: IconButton.filledTonal(
              onPressed: () => _showServiceDialog(context),
              icon: const Icon(Icons.add),
              tooltip: 'Add service',
            ),
          ),
          ...services.map(
            (service) => ServiceCard(
              service: service,
              trailing: PopupMenuButton<String>(
                tooltip: 'Manage ${service.name}',
                icon: const Icon(Icons.delete_outline, color: mutedInk),
                onSelected: (action) {
                  if (action == 'edit') {
                    _showServiceDialog(context, existingService: service);
                  } else {
                    _confirmRemoveService(context, service);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit service')),
                  PopupMenuItem(value: 'delete', child: Text('Delete service')),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return DashboardScroll(
      children: [
        const PageHeading(
          eyebrow: 'YOUR SALON AT A GLANCE',
          title: 'Good morning',
          subtitle: 'Here is what is happening at GlowBeauty.',
        ),
        SummaryStrip(
          items: [
            SummaryItem(
              label: 'Total bookings',
              value: '${bookings.length}',
              icon: Icons.calendar_month_outlined,
            ),
            SummaryItem(
              label: 'Customers',
              value: '${customers.length}',
              icon: Icons.people_outline,
            ),
            SummaryItem(
              label: 'Services',
              value: '${services.length}',
              icon: Icons.spa_outlined,
            ),
          ],
        ),
        const SizedBox(height: 26),
        const SectionHeading(title: 'Recent bookings'),
        const SizedBox(height: 10),
        ...bookings
            .take(3)
            .map(
              (booking) => BookingCard(booking: booking, showCustomer: true),
            ),
      ],
    );
  }

  Future<void> _showServiceDialog(
    BuildContext context, {
    BeautyService? existingService,
  }) async {
    final result = await showDialog<BeautyService>(
      context: context,
      builder: (context) =>
          _ServiceEditorDialog(existingService: existingService),
    );
    if (result == null) return;
    if (existingService == null) {
      onAddService(result);
    } else {
      onUpdateService(result);
    }
  }

  Future<void> _confirmRemoveService(
    BuildContext context,
    BeautyService service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete service?'),
        content: Text('Remove ${service.name} from the service list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) onRemoveService(service.id);
  }

  void _showCustomerDetails(BuildContext context, String customer) {
    final appointments = bookings
        .where((booking) => booking.customer == customer)
        .toList();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(customer),
        content: appointments.isEmpty
            ? const Text('No appointments yet.')
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: appointments
                      .map(
                        (booking) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${booking.service}\n${booking.date} · ${booking.time} · ${booking.status}',
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ServiceEditorDialog extends StatefulWidget {
  const _ServiceEditorDialog({required this.existingService});

  final BeautyService? existingService;

  @override
  State<_ServiceEditorDialog> createState() => _ServiceEditorDialogState();
}

class _ServiceEditorDialogState extends State<_ServiceEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late String _category;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingService?.name ?? '',
    );
    _priceController = TextEditingController(
      text: widget.existingService?.price.toString() ?? '',
    );
    _category = widget.existingService?.category ?? 'Skin care';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existingService = widget.existingService;
    final price = int.parse(_priceController.text.trim());
    Navigator.of(context).pop(
      BeautyService(
        id:
            existingService?.id ??
            'service-${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        category: _category,
        description:
            existingService?.description ??
            'A lovely little moment of self-care.',
        duration: existingService?.duration ?? '45 min',
        price: price,
        icon: existingService?.icon ?? '✦',
        imageAsset: existingService?.imageAsset ?? 'assets/images/skincare.jpg',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingService != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit service' : 'Add a service'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('service-name'),
                controller: _nameController,
                autofocus: !isEditing,
                decoration: const InputDecoration(labelText: 'Service name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a service name.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const ['Skin care', 'Hair', 'Nails', 'Makeup', 'Other']
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('service-price'),
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  return price == null || price <= 0
                      ? 'Enter a valid price.'
                      : null;
                },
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
        FilledButton(
          onPressed: _save,
          child: Text(isEditing ? 'Save changes' : 'Add service'),
        ),
      ],
    );
  }
}
