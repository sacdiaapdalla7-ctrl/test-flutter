import 'package:flutter/material.dart';

import '../models.dart';
import 'dashboard_widgets.dart';

class StaffDashboard extends StatelessWidget {
  const StaffDashboard({
    super.key,
    required this.tabIndex,
    required this.services,
    required this.bookings,
    required this.onStatusChanged,
  });

  final int tabIndex;
  final List<BeautyService> services;
  final List<BeautyBooking> bookings;
  final void Function(String id, String status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    if (tabIndex == 1) {
      return DashboardScroll(
        children: [
          const PageHeading(
            eyebrow: 'THE GLOW MENU',
            title: 'Our services',
            subtitle: 'Everything we have ready for your clients.',
          ),
          ...services.map((service) => ServiceCard(service: service)),
        ],
      );
    }

    return DashboardScroll(
      children: [
        const PageHeading(
          eyebrow: 'STAFF DASHBOARD',
          title: 'Appointments',
          subtitle: 'A lovely day starts with a little planning.',
        ),
        SummaryStrip(
          items: [
            SummaryItem(
              label: 'Today',
              value:
                  '${bookings.where((b) => b.date.startsWith('Today')).length}',
              icon: Icons.today_outlined,
            ),
            SummaryItem(
              label: 'Upcoming',
              value: '${bookings.length}',
              icon: Icons.event_available_outlined,
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeading(title: 'All appointments'),
        const SizedBox(height: 10),
        ...bookings.map(
          (booking) => BookingCard(
            booking: booking,
            showCustomer: true,
            onStatusChanged: (status) => onStatusChanged(booking.id, status),
          ),
        ),
      ],
    );
  }
}
