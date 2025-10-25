import 'package:flutter/material.dart';

class BookingDialog extends StatefulWidget {
  final Map<String, dynamic> ride;
  final Function(Map<String, dynamic>, int) onBooked;

  const BookingDialog({super.key, required this.ride, required this.onBooked});

  @override
  _BookingDialogState createState() => _BookingDialogState();
}

class _BookingDialogState extends State<BookingDialog> {
  int _selectedSeats = 1;

  @override
  Widget build(BuildContext context) {
    final int availableSeats =
        widget.ride['totalSeats'] - widget.ride['bookedSeats'];

    return AlertDialog(
      title: const Text('Book Ride'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('From: ${widget.ride['from']}'),
          Text('To: ${widget.ride['to']}'),
          Text('Time: ${widget.ride['time']} • ${widget.ride['date']}'),
          Text('Price: ₹${widget.ride['price']} per seat'),
          Text('Driver: ${widget.ride['driver']}'),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Seats: '),
              IconButton(
                onPressed:
                    _selectedSeats > 1
                        ? () => setState(() => _selectedSeats--)
                        : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$_selectedSeats'),
              IconButton(
                onPressed:
                    _selectedSeats < availableSeats
                        ? () => setState(() => _selectedSeats++)
                        : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Text(
            '$availableSeats seats available',
            style: TextStyle(
              color: availableSeats > 0 ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _confirmBooking,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple[300],
            foregroundColor: Colors.white,
          ),
          child: const Text('Confirm'),
        ),
      ],
    );
  }

  void _confirmBooking() {
    print(
      'BookingDialog: Confirming booking for $_selectedSeats seats',
    ); // Debug print
    final updatedRide = Map<String, dynamic>.from(widget.ride);
    updatedRide['bookedSeats'] = widget.ride['bookedSeats'] + _selectedSeats;
    updatedRide['passengers'] = List<String>.from(widget.ride['passengers'])
      ..add('John Doe'); // Mock passenger name

    widget.onBooked(updatedRide, _selectedSeats);
    Navigator.pop(context);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Booking Confirmed!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your booking has been confirmed.'),
                const SizedBox(height: 8),
                Text('From: ${widget.ride['from']}'),
                Text('To: ${widget.ride['to']}'),
                Text('Time: ${widget.ride['time']} • ${widget.ride['date']}'),
                Text('Seats: $_selectedSeats'),
                Text('Total Price: ₹${widget.ride['price'] * _selectedSeats}'),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[300],
                  foregroundColor: Colors.white,
                ),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }
}
