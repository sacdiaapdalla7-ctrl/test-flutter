import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import 'dashboard_widgets.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({
    super.key,
    required this.tabIndex,
    required this.services,
    required this.bookings,
    required this.onBook,
    required this.customerName,
  });

  final int tabIndex;
  final List<BeautyService> services;
  final List<BeautyBooking> bookings;
  final ValueChanged<BeautyService> onBook;
  final String customerName;

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  String _selectedCategory = 'All';

  List<BeautyService> get _visibleServices => _selectedCategory == 'All'
      ? widget.services
      : widget.services
            .where((service) => service.category == _selectedCategory)
            .toList();

  @override
  Widget build(BuildContext context) {
    if (widget.tabIndex == 1) {
      return DashboardScroll(
        children: [
          const PageHeading(
            eyebrow: 'YOUR SELF-CARE',
            title: 'My bookings',
            subtitle: 'All your lovely moments, in one place.',
          ),
          if (widget.bookings.isEmpty)
            const EmptyState(
              message: 'Your next little treat is waiting for you.',
            )
          else
            ...widget.bookings.map((booking) => BookingCard(booking: booking)),
        ],
      );
    }

    return DashboardScroll(
      children: [
        PageHeading(
          eyebrow: 'WELCOME BACK, ${widget.customerName.toUpperCase()}',
          title: 'Find your glow',
          subtitle: 'A moment for you, exactly when you need it.',
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFFF5E1E5), Color(0xFFFDF2F0)],
            ),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR BEAUTY RITUAL',
                      style: TextStyle(
                        color: rose,
                        fontSize: 10,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Feel good in your own glow.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Thoughtful care, made just for you.',
                      style: TextStyle(color: mutedInk, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/facial-treatment.jpg',
                  width: 86,
                  height: 106,
                  fit: BoxFit.cover,
                  semanticLabel: 'Facial treatment',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading(title: 'The Glow Edit'),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              InspirationCard(
                title: 'Makeup',
                subtitle: 'A touch of artistry',
                image: 'assets/images/makeup.jpg',
              ),
              SizedBox(width: 12),
              InspirationCard(
                title: 'Skin rituals',
                subtitle: 'Your daily glow',
                image: 'assets/images/skincare.jpg',
              ),
              SizedBox(width: 12),
              InspirationCard(
                title: 'Beauty essentials',
                subtitle: 'Little luxuries',
                image: 'assets/images/beauty-products.jpg',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4F1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: blush),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GENTLE SKIN CARE', style: TextStyle(color: rose, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text('Keep your routine simple: cleanse gently, moisturize, and use sunscreen in the daytime.', style: TextStyle(color: ink, fontSize: 13, height: 1.4)),
              SizedBox(height: 5),
              Text('Try new products one at a time and stop if they irritate your skin.', style: TextStyle(color: mutedInk, fontSize: 11, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading(
          title: 'Our services',
          trailing: 'A little something for you',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', 'Skin care', 'Hair', 'Nails', 'Makeup', 'Other']
              .map((category) => ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                    selectedColor: blush,
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        if (_visibleServices.isEmpty)
          const EmptyState(message: 'More lovely services are coming soon.')
        else
        ..._visibleServices.map(
          (service) => ServiceCard(
            service: service,
            actionLabel: 'Book',
            onAction: () => widget.onBook(service),
          ),
        ),
      ],
    );
  }
}

class InspirationCard extends StatelessWidget {
  const InspirationCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              image,
              width: 132,
              height: 94,
              fit: BoxFit.cover,
              semanticLabel: title,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          Text(subtitle, style: const TextStyle(color: mutedInk, fontSize: 10)),
        ],
      ),
    );
  }
}
