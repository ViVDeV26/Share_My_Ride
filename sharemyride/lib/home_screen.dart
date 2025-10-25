import 'package:flutter/material.dart';
import 'search_rides_screen.dart';
import 'main_screen.dart';
import 'ride_card.dart';
import 'regular_rides_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> nearbyRides = [
    {
      'id': '1',
      'from': 'Cyber City, Gurgaon',
      'to': 'Connaught Place, Delhi',
      'time': '09:30 AM',
      'date': 'Today',
      'driver': 'Rahul Kumar',
      'vehicle': 'Ola Prime',
      'totalSeats': 4,
      'bookedSeats': 2,
      'price': 150,
      'passengers': ['Priya S.', 'Amit K.'],
      'isRegular': false,
      'status': 'Active',
    },
    {
      'id': '2',
      'from': 'DLF Phase 3, Gurgaon',
      'to': 'Karol Bagh, Delhi',
      'time': '08:00 AM',
      'date': 'Tomorrow',
      'driver': 'Sneha Patel',
      'vehicle': 'Uber Go',
      'totalSeats': 3,
      'bookedSeats': 1,
      'price': 120,
      'passengers': ['Vikash M.'],
      'isRegular': true,
      'status': 'Active',
    },
  ];

  List<Map<String, dynamic>> regularRides = [];

  @override
  void initState() {
    super.initState();
    regularRides = nearbyRides.where((ride) => ride['isRegular'] == true).toList();
    print('Initial regularRides length: ${regularRides.length}'); // Debug print
  }

  void updateUpcomingRides(Map<String, dynamic> ride, int seatsBooked) {
    setState(() {
      if (!nearbyRides.any((r) => r['id'] == ride['id'])) {
        final bookedRide = {
          ...ride,
          'seatsBooked': seatsBooked,
          'status': 'Confirmed',
        };
        nearbyRides = List.from(nearbyRides)..add(bookedRide);
        if (ride['isRegular'] == true) {
          regularRides = List.from(regularRides)..add(bookedRide);
          print('Added booked ride to regularRides: ${regularRides.length}'); // Debug print
        }
      }
    });
  }

  void addPostedRide(Map<String, dynamic> newRide) {
    print('addPostedRide called in HomeScreen with ride: $newRide'); // Debug print
    setState(() {
      if (!nearbyRides.any((r) => r['id'] == newRide['id'])) {
        nearbyRides = List.from(nearbyRides)..add(newRide);
        print('New nearbyRides length: ${nearbyRides.length}'); // Debug print
      } else {
        print('Ride with id ${newRide['id']} already exists in nearbyRides');
      }
      if (newRide['isRegular'] == true && !regularRides.any((r) => r['id'] == newRide['id'])) {
        regularRides = List.from(regularRides)..add(newRide);
        print('New regularRides length: ${regularRides.length}'); // Debug print
      } else if (newRide['isRegular'] == true) {
        print('Ride with id ${newRide['id']} already exists in regularRides');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RideShare'),
        backgroundColor: Colors.purple[300],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple[300],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Find your perfect ride',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Share rides, save money, make friends',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SearchRidesScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.grey),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Where are you going?',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nearby Rides',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  nearbyRides.isEmpty
                      ? const Center(
                          child: Text(
                            'No rides available',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: nearbyRides.length,
                          itemBuilder: (context, index) {
                            final ride = nearbyRides[index];
                            return RideCard(
                              key: ValueKey('nearby_${ride['id']}'),
                              ride: ride,
                              onRideUpdated: (updatedRide) {
                                setState(() {
                                  final index = nearbyRides.indexWhere(
                                    (r) => r['id'] == updatedRide['id'],
                                  );
                                  if (index != -1) {
                                    nearbyRides[index] = updatedRide;
                                  }
                                  if (updatedRide['isRegular'] == true) {
                                    final regularIndex = regularRides.indexWhere(
                                      (r) => r['id'] == updatedRide['id'],
                                    );
                                    if (regularIndex != -1) {
                                      regularRides[regularIndex] = updatedRide;
                                    }
                                  }
                                });
                              },
                              onRideBooked: (updatedRide, seatsBooked) {
                                final mainState = context
                                    .findAncestorStateOfType<MainScreenState>();
                                if (mainState != null) {
                                  mainState.handleRideBooked(
                                    updatedRide,
                                    seatsBooked,
                                  );
                                  updateUpcomingRides(updatedRide, seatsBooked);
                                }
                              },
                            );
                          },
                        ),
                  const SizedBox(height: 20),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.add_circle,
                          title: 'Post Ride',
                          subtitle: 'Share your cab',
                          color: Colors.green,
                          onTap: () {
                            final mainState = context
                                .findAncestorStateOfType<MainScreenState>();
                            if (mainState != null) {
                              mainState.setCurrentIndex(2);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.repeat,
                          title: 'Regular Rides',
                          subtitle: 'Daily commutes',
                          color: Colors.orange,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RegularRidesScreen(
                                  regularRides: regularRides,
                                  onRideBooked: (updatedRide, seatsBooked) {
                                    final mainState = context
                                        .findAncestorStateOfType<MainScreenState>();
                                    if (mainState != null) {
                                      mainState.handleRideBooked(
                                        updatedRide,
                                        seatsBooked,
                                      );
                                      updateUpcomingRides(updatedRide, seatsBooked);
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}