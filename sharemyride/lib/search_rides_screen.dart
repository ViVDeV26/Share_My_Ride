import 'package:flutter/material.dart';
import 'ride_card.dart';
import 'main_screen.dart';

class SearchRidesScreen extends StatefulWidget {
  final Function(Map<String, dynamic>, int)? onRideBooked;

  const SearchRidesScreen({super.key, this.onRideBooked});

  @override
  _SearchRidesScreenState createState() => _SearchRidesScreenState();
}

class _SearchRidesScreenState extends State<SearchRidesScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  List<Map<String, dynamic>> filteredRides = [];

  List<Map<String, dynamic>> availableRides = [
    {
      'id': '1',
      'from': 'Gurgaon, Haryana',
      'to': 'Connaught Place, Delhi',
      'time': '09:00 AM',
      'date': 'Tomorrow',
      'driver': 'Rahul Sharma',
      'vehicle': 'Uber Go',
      'totalSeats': 4,
      'bookedSeats': 1,
      'price': 150,
      'passengers': ['Jane Doe'],
      'status': 'Active',
      'isRegular': false,
    },
    {
      'id': '2',
      'from': 'Noida, UP',
      'to': 'India Gate, Delhi',
      'time': '10:30 AM',
      'date': 'Today',
      'driver': 'Priya Singh',
      'vehicle': 'Ola Mini',
      'totalSeats': 3,
      'bookedSeats': 0,
      'price': 120,
      'passengers': [],
      'status': 'Active',
      'isRegular': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    filteredRides = availableRides;
  }

  void _filterRides() {
    final from = _fromController.text.toLowerCase();
    final to = _toController.text.toLowerCase();

    setState(() {
      filteredRides =
          availableRides.where((ride) {
            final rideFrom = ride['from'].toString().toLowerCase();
            final rideTo = ride['to'].toString().toLowerCase();
            return rideFrom.contains(from) && rideTo.contains(to);
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Rides'),
        backgroundColor: Colors.purple[300],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _fromController,
                  decoration: InputDecoration(
                    labelText: 'From',
                    prefixIcon: const Icon(
                      Icons.radio_button_checked,
                      color: Colors.green,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (_) => _filterRides(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _toController,
                  decoration: InputDecoration(
                    labelText: 'To',
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (_) => _filterRides(),
                ),
              ],
            ),
          ),
          Expanded(
            child:
                filteredRides.isEmpty
                    ? const Center(
                      child: Text(
                        'No rides found',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredRides.length,
                      itemBuilder: (context, index) {
                        return RideCard(
                          ride: filteredRides[index],
                          onRideUpdated: (updatedRide) {
                            setState(() {
                              filteredRides[index] = updatedRide;
                              final originalIndex = availableRides.indexWhere(
                                (ride) => ride['id'] == updatedRide['id'],
                              );
                              if (originalIndex != -1) {
                                availableRides[originalIndex] = updatedRide;
                              }
                            });
                          },
                          onRideBooked: (updatedRide, seatsBooked) {
                            final mainState =
                                context
                                    .findAncestorStateOfType<MainScreenState>();
                            if (mainState != null) {
                              mainState.handleRideBooked(
                                updatedRide,
                                seatsBooked,
                              );
                            }
                          },
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
