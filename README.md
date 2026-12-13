# GlowBeauty

A simple Flutter sample app for a beauty salon. It includes a customer, staff,
and admin dashboard with sample data stored in memory. It does not require
Firebase, a server, or payment setup.

## Run in VS Code

1. Open this folder in VS Code and make sure the Flutter extension is installed.
2. Select a Flutter device or emulator.
3. Run `flutter pub get`.
4. Press **F5** or run `flutter run` in the terminal.

The welcome screen leads to the customer dashboard. Use the role menu in the
top-right to switch between customer, staff, and admin views, or open Login and
Register.

Demo sign-in accounts:

- Customer: `amara@glowbeauty.com` / `glow123`
- Staff: `staff@glowbeauty.com` / `staff123`
- Admin: `admin@glowbeauty.com` / `admin123`

## Included

- **Customer:** browse services, make a sample appointment, and view bookings.
- **Staff:** view appointments, update their status, and view services.
- **Admin:** see booking totals and sample customers, and add, edit, or remove services.

Bookings, services, and registered accounts are kept in app memory and reset
when the app is restarted. Demo sign-in is local only and is not production
authentication.

## Image assets

Salon photos are stored locally in `assets/images`, so they load without an
internet connection. Photos are from Pexels:

- [Hairstyle](https://www.pexels.com/photo/woman-with-hairdo-in-saloon-15868761/)
- [Facial treatment](https://www.pexels.com/photo/woman-getting-a-facial-treatment-7446659/)
- [Makeup](https://www.pexels.com/photo/woman-having-her-makeup-done-in-front-of-a-ring-light-5149734/)
- [Skincare](https://www.pexels.com/photo/woman-in-black-long-sleeve-shirt-holding-smartphone-4612122/)
- [Beauty products](https://www.pexels.com/photo/bathroom-corner-with-cosmetics-10574130/)
- [Nail care](https://www.pexels.com/photo/two-small-bottle-on-a-wooden-tray-20849460/)
