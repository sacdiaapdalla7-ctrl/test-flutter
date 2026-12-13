import 'package:cloud_firestore/cloud_firestore.dart';

import '../models.dart';
import '../sample_data.dart';

class SalonDataService {
  SalonDataService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _services =>
      _firestore.collection('services');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection('bookings');

  Future<void> ensureDefaultServices() async {
    final existing = await _services.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = _firestore.batch();
    for (final service in sampleServices) {
      batch.set(_services.doc(service.id), {
        'name': service.name,
        'category': service.category,
        'description': service.description,
        'duration': service.duration,
        'price': service.price,
        'icon': service.icon,
        'imageAsset': service.imageAsset,
      });
    }
    await batch.commit();
  }

  Stream<List<BeautyService>> watchServices() => _services.snapshots().map((snapshot) {
    if (snapshot.docs.isEmpty) return sampleServices;
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return BeautyService(
        id: doc.id,
        name: data['name'] as String? ?? '',
        category: data['category'] as String? ?? 'Skin care',
        description: data['description'] as String? ?? '',
        duration: data['duration'] as String? ?? '',
        price: (data['price'] as num?)?.toInt() ?? 0,
        icon: data['icon'] as String? ?? '✦',
        imageAsset: data['imageAsset'] as String? ?? 'assets/images/skincare.jpg',
      );
    }).toList();
  });

  Stream<List<BeautyBooking>> watchBookings({
    required String userId,
    required bool staffView,
  }) {
    final query = staffView
        ? _bookings.orderBy('createdAt', descending: true)
        : _bookings.where('userId', isEqualTo: userId);
    return query.snapshots().map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      return BeautyBooking(
        id: doc.id,
        customer: data['customer'] as String? ?? '',
        service: data['service'] as String? ?? '',
        date: data['date'] as String? ?? '',
        time: data['time'] as String? ?? '',
        customerEmail: data['customerEmail'] as String?,
        status: data['status'] as String? ?? 'Confirmed',
      );
    }).toList());
  }

  Future<void> addBooking(BeautyBooking booking, {required String userId}) =>
      _bookings.add({
        'userId': userId,
        'customer': booking.customer,
        'customerEmail': booking.customerEmail,
        'service': booking.service,
        'date': booking.date,
        'time': booking.time,
        'status': booking.status,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> updateBookingStatus(String id, String status) =>
      _bookings.doc(id).update({'status': status});

  Future<void> saveService(BeautyService service) => _services.doc(service.id).set({
    'name': service.name,
    'category': service.category,
    'description': service.description,
    'duration': service.duration,
    'price': service.price,
    'icon': service.icon,
    'imageAsset': service.imageAsset,
  });

  Future<void> deleteService(String id) => _services.doc(id).delete();
}
