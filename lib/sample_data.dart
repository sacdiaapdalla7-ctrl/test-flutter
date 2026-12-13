import 'models.dart';

const sampleServices = <BeautyService>[
  BeautyService(
    id: 'facial',
    name: 'Radiance facial',
    category: 'Skin care',
    description: 'A glow-boosting reset for your skin.',
    duration: '60 min',
    price: 85,
    icon: '✦',
    imageAsset: 'assets/images/facial-treatment.jpg',
  ),
  BeautyService(
    id: 'blowout',
    name: 'Signature blowout',
    category: 'Hair',
    description: 'Soft, polished style made to last.',
    duration: '45 min',
    price: 55,
    icon: '♡',
    imageAsset: 'assets/images/hairstyle.jpg',
  ),
  BeautyService(
    id: 'manicure',
    name: 'Luxury manicure',
    category: 'Nails',
    description: 'A little self-care, down to the details.',
    duration: '50 min',
    price: 45,
    icon: '✿',
    imageAsset: 'assets/images/nail-care.jpg',
  ),
];

const sampleBookings = <BeautyBooking>[
  BeautyBooking(
    id: 'booking-1',
    customer: 'Amara Johnson',
    service: 'Radiance facial',
    date: 'Today, Dec 12',
    time: '10:30 AM',
    customerEmail: 'amara@glowbeauty.com',
  ),
  BeautyBooking(
    id: 'booking-2',
    customer: 'Sofia Martinez',
    service: 'Signature blowout',
    date: 'Today, Dec 12',
    time: '1:00 PM',
    customerEmail: 'sofia@example.com',
    status: 'In progress',
  ),
  BeautyBooking(
    id: 'booking-3',
    customer: 'Olivia Chen',
    service: 'Luxury manicure',
    date: 'Tomorrow, Dec 13',
    time: '11:15 AM',
    customerEmail: 'olivia@example.com',
  ),
];

const sampleCustomers = <String>[
  'Amara Johnson',
  'Sofia Martinez',
  'Olivia Chen',
  'Isabella Brown',
  'Mia Thompson',
];
