import 'package:flutter/material.dart';
import 'booking_dialog.dart';

class RideCard extends StatelessWidget {
  final Map<String, dynamic> ride;
  final Function(Map<String, dynamic>) onRideUpdated;
  final Function(Map<String, dynamic>, int)? onRideBooked;

  const RideCard({
    super.key,
    required this.ride,
    required this.onRideUpdated,
    this.onRideBooked,
  });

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
                  Text(
                    '₹${ride['price']}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[300],
                    ),
                  ),
                  const SizedBox(height: 4),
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
              CircleAvatar(
                radius: 12,
                child: Text(
                  ride['driver'] != null && ride['driver'].isNotEmpty
                      ? ride['driver'][0]
                      : 'D',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Text('Driver: ${ride['driver']}'),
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
          if (ride['isRegular']) ...[
            const SizedBox(height: 8),
            Container(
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
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  availableSeats > 0 && ride['status'] == 'Active'
                      ? () => _showBookingDialog(context)
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[300],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Book'),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => BookingDialog(
            ride: ride,
            onBooked: (updatedRide, seatsBooked) {
              print(
                'RideCard: Booking confirmed for $seatsBooked seats',
              ); // Debug print
              onRideUpdated(updatedRide);
              if (onRideBooked != null) {
                onRideBooked!(updatedRide, seatsBooked);
              }
            },
          ),
    );
  }
}
