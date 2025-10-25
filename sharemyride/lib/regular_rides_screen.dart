import 'package:flutter/material.dart';
import 'ride_card.dart';

class RegularRidesScreen extends StatefulWidget {
  final List<Map<String, dynamic>> regularRides;
  final Function(Map<String, dynamic>, int)? onRideBooked;

  const RegularRidesScreen({
    super.key,
    required this.regularRides,
    this.onRideBooked,
  });

  @override
  _RegularRidesScreenState createState() => _RegularRidesScreenState();
}

class _RegularRidesScreenState extends State<RegularRidesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Regular Rides'),
        backgroundColor: Colors.purple[300],
        foregroundColor: Colors.white,
      ),
      body: widget.regularRides.isEmpty
          ? const Center(
              child: Text(
                'No regular rides available',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.regularRides.length,
              itemBuilder: (context, index) {
                final ride = widget.regularRides[index];
                return RideCard(
                  key: ValueKey('regular_${ride['id']}'),
                  ride: ride,
                  onRideUpdated: (updatedRide) {
                    setState(() {
                      widget.regularRides[index] = updatedRide;
                    });
                  },
                  onRideBooked: widget.onRideBooked,
                );
              },
            ),
    );
  }
}