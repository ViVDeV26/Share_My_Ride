// ignore_for_file: avoid_print

import 'package:flutter/material.dart';

class MyRidesScreen extends StatefulWidget {
  const MyRidesScreen({super.key});

  @override
  MyRidesScreenState createState() => MyRidesScreenState();
}

class MyRidesScreenState extends State<MyRidesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> postedRides = [];
  List<Map<String, dynamic>> bookedRides = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    print('MyRidesScreen initialized'); // Debug print
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _cancelRide(String rideId) {
    setState(() {
      bookedRides.removeWhere((ride) => ride['id'] == rideId);
    });
  }

  void _cancelPostedRide(String rideId) {
    setState(() {
      postedRides.removeWhere((ride) => ride['id'] == rideId);
    });
  }

  void addPostedRide(Map<String, dynamic> newRide) {
    print('addPostedRide called with ride: $newRide'); // Debug print
    print('Current postedRides length: ${postedRides.length}'); // Debug print
    setState(() {
      postedRides = List.from(postedRides)..add(newRide);
      _tabController.animateTo(0); // Switch to Posted by Me tab
      print('New postedRides length: ${postedRides.length}'); // Debug print
    });
  }

  void addBookedRide(Map<String, dynamic> newRide, int seatsBooked) {
    print(
      'addBookedRide called with ride: $newRide and seats: $seatsBooked',
    ); // Debug print
    setState(() {
      if (!bookedRides.any((ride) => ride['id'] == newRide['id'])) {
        final bookedRide = {
          ...newRide,
          'seatsBooked': seatsBooked,
          'status': 'Confirmed',
        };
        bookedRides = List.from(bookedRides)..add(bookedRide);
        _tabController.animateTo(1); // Switch to Booked by Me tab
        print('New bookedRides length: ${bookedRides.length}'); // Debug print
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print('Building MyRidesScreen'); // Debug print
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rides'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [Tab(text: 'Posted by Me'), Tab(text: 'Booked by Me')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPostedRides(), _buildBookedRides()],
      ),
    );
  }

  Widget _buildPostedRides() {
    print('Building posted rides, count: ${postedRides.length}'); // Debug print
    if (postedRides.isEmpty) {
      return const Center(
        child: Text(
          'No rides posted yet',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      key: UniqueKey(), // Force rebuild
      padding: const EdgeInsets.all(16),
      itemCount: postedRides.length,
      itemBuilder: (context, index) {
        final ride = postedRides[index];
        print('Building ride at index $index: $ride'); // Debug print
        return _PostedRideCard(
          ride: ride,
          onCancel: () => _cancelPostedRide(ride['id']),
        );
      },
    );
  }

  Widget _buildBookedRides() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookedRides.length,
      itemBuilder: (context, index) {
        final ride = bookedRides[index];
        return _BookedRideCard(
          ride: ride,
          onCancel: () => _cancelRide(ride['id']),
        );
      },
    );
  }
}

class _PostedRideCard extends StatelessWidget {
  final Map<String, dynamic> ride;
  final VoidCallback onCancel;

  const _PostedRideCard({required this.ride, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final int availableSeats = ride['totalSeats'] - ride['bookedSeats'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.radio_button_checked,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride['from'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride['to'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          ride['status'] == 'Active'
                              ? Colors.green.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ride['status'].toString().toUpperCase(),
                      style: TextStyle(
                        color:
                            ride['status'] == 'Active'
                                ? Colors.green[800]
                                : Colors.grey[800],
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${ride['price']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${ride['time']} • ${ride['date']}'),
              const SizedBox(width: 16),
              const Icon(Icons.directions_car, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(ride['vehicle']),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Seats: ${ride['bookedSeats']}/${ride['totalSeats']}'),
              const Spacer(),
              Text(
                '$availableSeats available',
                style: TextStyle(
                  color: availableSeats > 0 ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (ride['passengers'].isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Passengers: ${ride['passengers'].join(', ')}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showRideDetails(context, ride),
                  child: const Text('View Details'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      ride['status'] == 'Active'
                          ? () => _showCancelDialog(context)
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancel Ride'),
            content: const Text('Are you sure you want to cancel this ride?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onCancel();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ride cancelled successfully'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Yes, Cancel'),
              ),
            ],
          ),
    );
  }

  void _showRideDetails(BuildContext context, Map<String, dynamic> ride) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Ride Details'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('From: ${ride['from']}'),
                Text('To: ${ride['to']}'),
                Text('Time: ${ride['time']} • ${ride['date']}'),
                Text('Vehicle: ${ride['vehicle']}'),
                Text('Price: ₹${ride['price']} per seat'),
                Text('Total Seats: ${ride['totalSeats']}'),
                Text('Booked Seats: ${ride['bookedSeats']}'),
                Text('Status: ${ride['status']}'),
                if (ride['passengers'].isNotEmpty)
                  Text('Passengers: ${ride['passengers'].join(', ')}'),
              ],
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

class _BookedRideCard extends StatelessWidget {
  final Map<String, dynamic> ride;
  final VoidCallback onCancel;

  const _BookedRideCard({required this.ride, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.radio_button_checked,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride['from'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride['to'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(ride['status']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ride['status'].toString().toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(ride['status']),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${ride['price']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${ride['time']} • ${ride['date']}'),
              const SizedBox(width: 16),
              const Icon(Icons.directions_car, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(ride['vehicle']),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const CircleAvatar(
                radius: 12,
                child: Text('S', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Text('Driver: ${ride['driver']}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Seats booked: ${ride['seatsBooked']}',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          if (ride['isRegular'])
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'REGULAR RIDE',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _contactDriver(context, ride),
                  child: const Text('Contact Driver'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      ride['status'] == 'Confirmed'
                          ? () => _cancelBooking(context)
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green[800]!;
      case 'completed':
        return Colors.blue[800]!;
      case 'cancelled':
        return Colors.red[800]!;
      default:
        return Colors.grey[800]!;
    }
  }

  void _contactDriver(BuildContext context, Map<String, dynamic> ride) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Contact Driver'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Driver: ${ride['driver']}'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.phone),
                        label: const Text('Call'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.message),
                        label: const Text('Message'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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

  void _cancelBooking(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancel Booking'),
            content: const Text(
              'Are you sure you want to cancel this booking?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onCancel();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Booking cancelled successfully'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Yes, Cancel'),
              ),
            ],
          ),
    );
  }
}
