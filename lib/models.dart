enum DashboardRole { customer, staff, admin }

class BeautyUser {
  const BeautyUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final DashboardRole role;
}

class BeautyService {
  const BeautyService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.duration,
    required this.price,
    required this.icon,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String duration;
  final int price;
  final String icon;
  final String imageAsset;
}

class BeautyBooking {
  const BeautyBooking({
    required this.id,
    required this.customer,
    required this.service,
    required this.date,
    required this.time,
    this.customerEmail,
    this.status = 'Confirmed',
  });

  final String id;
  final String customer;
  final String service;
  final String date;
  final String time;
  final String? customerEmail;
  final String status;

  BeautyBooking copyWith({String? status}) => BeautyBooking(
    id: id,
    customer: customer,
    service: service,
    date: date,
    time: time,
    customerEmail: customerEmail,
    status: status ?? this.status,
  );
}
