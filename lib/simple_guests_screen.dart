import 'package:flutter/material.dart';
import 'controllers/guest_controller.dart';

class SimpleGuestsScreen extends StatefulWidget {
  const SimpleGuestsScreen({super.key, required this.controller});

  final GuestController controller;

  @override
  State<SimpleGuestsScreen> createState() => _SimpleGuestsScreenState();
}

class _SimpleGuestsScreenState extends State<SimpleGuestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Guests'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final guests = widget.controller.guests;

          if (guests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No guests yet',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Guests will appear here when added to the database',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: guests.length,
            itemBuilder: (context, index) {
              final guest = guests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(guest.fullName[0].toUpperCase()),
                  ),
                  title: Text(guest.fullName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Phone: ${guest.phoneNumber}'),
                      if (guest.email != null) Text('Email: ${guest.email}'),
                      Text('Rent: ₦${guest.monthlyRent.toStringAsFixed(0)}'),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
