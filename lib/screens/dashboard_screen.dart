import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

import '../main.dart';
import '../models.dart';
import '../sample_data.dart';
import '../services/authentication_service.dart';
import '../services/salon_data_service.dart';
import 'admin_dashboard.dart';
import 'auth_dialog.dart';
import 'booking_dialog.dart';
import 'customer_dashboard.dart';
import 'staff_dashboard.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.authenticationRepository});

  final AuthenticationRepository? authenticationRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardRole _role = DashboardRole.customer;
  int _tabIndex = 0;
  List<BeautyService> _services = List.of(sampleServices);
  List<BeautyBooking> _bookings = [];
  late final AuthenticationRepository _authenticationService;
  final _salonDataService = SalonDataService();
  StreamSubscription<List<BeautyService>>? _servicesSubscription;
  StreamSubscription<List<BeautyBooking>>? _bookingsSubscription;
  BeautyUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _authenticationService =
        widget.authenticationRepository ?? AuthenticationService();
    _servicesSubscription = _salonDataService.watchServices().listen(
      (services) {
        if (mounted) setState(() => _services = services);
      },
      onError: (_) => _showMessage('Could not load services from Firebase.', isError: true),
    );
    _restoreSignedInUser();
  }

  @override
  void dispose() {
    _servicesSubscription?.cancel();
    _bookingsSubscription?.cancel();
    super.dispose();
  }

  void _watchBookingsFor(BeautyUser? user) {
    _bookingsSubscription?.cancel();
    if (user == null) {
      setState(() => _bookings = []);
      return;
    }
    _bookingsSubscription = _salonDataService
        .watchBookings(
          userId: user.uid,
          staffView: user.role != DashboardRole.customer,
        )
        .listen(
          (bookings) {
            if (mounted) setState(() => _bookings = bookings);
          },
          onError: (_) => _showMessage('Could not load bookings from Firebase.', isError: true),
        );
  }

  Future<void> _restoreSignedInUser() async {
    try {
      final user = await _authenticationService.restoreSession();
      if (!mounted || user == null) return;
      setState(() {
        _currentUser = user;
        _role = user.role;
      });
      _watchBookingsFor(user);
      if (user.role != DashboardRole.customer) {
        try {
          await _salonDataService.ensureDefaultServices();
        } on FirebaseException {
          _showMessage('Could not prepare the service list.', isError: true);
        }
      }
    } on FirebaseException {
      // Keep the guest dashboard available when the saved session is invalid.
    }
  }

  List<String> get _customers {
    final names = <String>{...sampleCustomers};
    if (_currentUser?.role == DashboardRole.customer) {
      names.add(_currentUser!.name);
    }
    for (final booking in _bookings) {
      names.add(booking.customer);
    }
    return names.toList();
  }

  String get _roleLabel => switch (_role) {
    DashboardRole.customer => 'Customer',
    DashboardRole.staff => 'Staff',
    DashboardRole.admin => 'Admin',
  };

  List<String> get _tabs => switch (_role) {
    DashboardRole.customer => ['Discover', 'My bookings'],
    DashboardRole.staff => ['Appointments', 'Services'],
    DashboardRole.admin => ['Overview', 'Customers', 'Services'],
  };

  List<IconData> get _icons => switch (_role) {
    DashboardRole.customer => [
      Icons.spa_outlined,
      Icons.calendar_month_outlined,
    ],
    DashboardRole.staff => [Icons.event_note_outlined, Icons.spa_outlined],
    DashboardRole.admin => [
      Icons.space_dashboard_outlined,
      Icons.people_outline,
      Icons.spa_outlined,
    ],
  };

  Future<void> _handleRoleMenuSelection(String action) async {
    if (action == 'login' || action == 'register') {
      await _showAuthDialog(isRegistration: action == 'register');
      return;
    }
    if (action == 'logout') {
      try {
        await _authenticationService.signOut();
        if (!mounted) return;
        setState(() {
          _currentUser = null;
          _role = DashboardRole.customer;
          _tabIndex = 0;
          _bookings = [];
        });
        _watchBookingsFor(null);
        _showMessage('You have been signed out.');
      } on FirebaseAuthException {
        _showMessage('Could not sign out. Please try again.', isError: true);
      }
      return;
    }
    _showMessage('That dashboard action is not available.', isError: true);
  }

  Future<void> _showAuthDialog({required bool isRegistration}) async {
    final user = await showDialog<BeautyUser>(
      context: context,
      builder: (context) => AuthDialog(
        isRegistration: isRegistration,
        authenticationRepository: _authenticationService,
      ),
    );
    if (!mounted || user == null) return;

    setState(() {
      _currentUser = user;
      _role = user.role;
      _tabIndex = 0;
    });
    _watchBookingsFor(user);
    if (user.role != DashboardRole.customer) {
      try {
        await _salonDataService.ensureDefaultServices();
      } on FirebaseException {
        _showMessage('Could not prepare the service list.', isError: true);
      }
    }
    _showMessage(
      isRegistration
          ? 'Account created. Welcome, ${user.name}!'
          : 'Welcome back, ${user.name}!',
    );
  }

  Future<void> _bookService(BeautyService service) async {
    final user = _currentUser;
    if (user == null) {
      _showMessage('Please log in or register before booking.', isError: true);
      return;
    }
    final booking = await showDialog<BeautyBooking>(
      context: context,
      builder: (context) => BookingDialog(
        service: service,
        customerName: user.name,
        customerEmail: user.email,
      ),
    );
    if (!mounted || booking == null) return;
    try {
      await _salonDataService.addBooking(booking, userId: user.uid);
      _showMessage('${booking.service} booked for ${booking.date} at ${booking.time}.');
    } on FirebaseException {
      _showMessage('Could not save your booking. Please try again.', isError: true);
    }
  }

  void _updateBooking(String id, String status) {
    final index = _bookings.indexWhere((booking) => booking.id == id);
    if (index == -1) {
      _showMessage('Appointment not found.', isError: true);
      return;
    }
    final booking = _bookings[index];
    if (booking.status == status) {
      _showMessage('${booking.service} is already $status.');
      return;
    }
    _saveBookingStatus(booking, status);
  }

  Future<void> _saveBookingStatus(BeautyBooking booking, String status) async {
    try {
      await _salonDataService.updateBookingStatus(booking.id, status);
      _showMessage('${booking.service} status updated to $status.');
    } on FirebaseException {
      _showMessage('Could not update the appointment. Please try again.', isError: true);
    }
  }

  void _addService(BeautyService service) {
    _saveService(service, 'added');
  }

  void _updateService(BeautyService updatedService) {
    final index = _services.indexWhere(
      (service) => service.id == updatedService.id,
    );
    if (index == -1) {
      _showMessage('Service not found.', isError: true);
      return;
    }
    _saveService(updatedService, 'updated');
  }

  Future<void> _saveService(BeautyService service, String action) async {
    try {
      await _salonDataService.saveService(service);
      _showMessage('${service.name} $action.');
    } on FirebaseException {
      _showMessage('Could not save this service. Please try again.', isError: true);
    }
  }

  void _removeService(String id) {
    final index = _services.indexWhere((service) => service.id == id);
    if (index == -1) {
      _showMessage('Service not found.', isError: true);
      return;
    }
    final serviceName = _services[index].name;
    _deleteService(id, serviceName);
  }

  Future<void> _deleteService(String id, String name) async {
    try {
      await _salonDataService.deleteService(id);
      _showMessage('$name removed from services.');
    } on FirebaseException {
      _showMessage('Could not remove this service. Please try again.', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_role) {
      DashboardRole.customer => CustomerDashboard(
        tabIndex: _tabIndex,
        services: _services,
        bookings: _bookings
            .where(
              (booking) =>
                  booking.customerEmail == _currentUser?.email ||
                  (booking.customerEmail == null &&
                      booking.customer == (_currentUser?.name ?? 'Guest')),
            )
            .toList(),
        onBook: _bookService,
        customerName: _currentUser?.name ?? 'Guest',
      ),
      DashboardRole.staff => StaffDashboard(
        tabIndex: _tabIndex,
        services: _services,
        bookings: _bookings,
        onStatusChanged: _updateBooking,
      ),
      DashboardRole.admin => AdminDashboard(
        tabIndex: _tabIndex,
        services: _services,
        bookings: _bookings,
        onAddService: _addService,
        onUpdateService: _updateService,
        onRemoveService: _removeService,
        customers: _customers,
      ),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const Icon(Icons.spa_rounded, color: rose, size: 24),
            const SizedBox(width: 8),
            const Text(
              'GlowBeauty',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Account options',
            onSelected: _handleRoleMenuSelection,
            itemBuilder: (context) => _currentUser == null
                ? const [
                    PopupMenuItem(value: 'login', child: Text('Login')),
                    PopupMenuItem(value: 'register', child: Text('Register')),
                  ]
                : const [
                    PopupMenuItem(value: 'logout', child: Text('Sign out')),
                  ],
            child: Container(
              margin: const EdgeInsets.only(right: 18),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: blush,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Text(
                    _roleLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: page),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: List.generate(
          _tabs.length,
          (index) => NavigationDestination(
            icon: Icon(_icons[index]),
            label: _tabs[index],
          ),
        ),
      ),
    );
  }
}
