// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'main_screen.dart';

class PostRideScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onRidePosted;

  const PostRideScreen({super.key, required this.onRidePosted});

  @override
  _PostRideScreenState createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedVehicle = 'Ola';
  int _totalSeats = 4;
  bool _isRegularRide = false;
  final List<String> _regularDays = [];

  final List<String> vehicles = ['Ola', 'Uber', 'Rapido', 'Other'];
  final List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post a Ride'),
        backgroundColor: Colors.purple[300],
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ride Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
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
                validator:
                    (value) =>
                        value?.isEmpty ?? true
                            ? 'Please enter starting point'
                            : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _toController,
                decoration: InputDecoration(
                  labelText: 'To',
                  prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator:
                    (value) =>
                        value?.isEmpty ?? true
                            ? 'Please enter destination'
                            : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Time',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(_selectedTime.format(context)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedVehicle,
                decoration: InputDecoration(
                  labelText: 'Vehicle Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items:
                    vehicles
                        .map(
                          (vehicle) => DropdownMenuItem(
                            value: vehicle,
                            child: Text(vehicle),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => _selectedVehicle = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Total Seats: $_totalSeats')),
                  IconButton(
                    onPressed:
                        _totalSeats > 1
                            ? () => setState(() => _totalSeats--)
                            : null,
                    icon: const Icon(Icons.remove),
                  ),
                  IconButton(
                    onPressed:
                        _totalSeats < 8
                            ? () => setState(() => _totalSeats++)
                            : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price per seat (₹)',
                  prefixIcon: const Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Please enter price' : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: _isRegularRide,
                    onChanged:
                        (value) => setState(() => _isRegularRide = value!),
                  ),
                  Expanded(child: const Text('This is a regular/daily ride')),
                ],
              ),
              if (_isRegularRide) ...[
                const SizedBox(height: 16),
                const Text(
                  'Select days:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children:
                      weekDays
                          .map(
                            (day) => FilterChip(
                              label: Text(day),
                              selected: _regularDays.contains(day),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _regularDays.add(day);
                                  } else {
                                    _regularDays.remove(day);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _postRide,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[300],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Post Ride',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  void _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  void _postRide() {
    if (_formKey.currentState!.validate()) {
      if (_isRegularRide && _regularDays.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one day for regular ride'),
          ),
        );
        return;
      }

      print('Creating new ride...'); // Debug print
      final newRide = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'from': _fromController.text,
        'to': _toController.text,
        'time': _selectedTime.format(context),
        'date':
            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
        'vehicle': _selectedVehicle,
        'totalSeats': _totalSeats,
        'bookedSeats': 0,
        'price': int.parse(_priceController.text),
        'passengers': <String>[],
        'status': 'Active',
        'isRegular': _isRegularRide,
        'regularDays': List<String>.from(_regularDays),
        'driver': 'John Doe', // Add driver field for compatibility
      };
      print('New ride created: $newRide'); // Debug print

      // Call onRidePosted
      widget.onRidePosted(newRide);
      print('onRidePosted called'); // Debug print

      _clearForm();

      // Show success dialog
      showDialog(
        context: context,
        builder:
            (dialogContext) => Builder(
              builder:
                  (innerContext) => AlertDialog(
                    title: const Text('Ride Posted Successfully!'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your ride has been posted successfully.'),
                        const SizedBox(height: 8),
                        Text('From: ${newRide['from']}'),
                        Text('To: ${newRide['to']}'),
                        Text('Time: ${newRide['time']} • ${newRide['date']}'),
                        Text('Price: ₹${newRide['price']} per seat'),
                      ],
                    ),
                    actions: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(innerContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[300],
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
            ),
      );
    }
  }

  void _clearForm() {
    _fromController.clear();
    _toController.clear();
    _priceController.clear();
    setState(() {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
      _selectedVehicle = 'Ola';
      _totalSeats = 4;
      _isRegularRide = false;
      _regularDays.clear();
    });
  }
}
