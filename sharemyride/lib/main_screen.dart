import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'search_rides_screen.dart';
import 'post_ride_screen.dart';
import 'my_rides_screen.dart';
import 'profile_screen.dart';
import 'regular_rides_screen.dart'; // Import the new screen

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final _myRidesKey = GlobalKey<MyRidesScreenState>();
  final _homeScreenKey = GlobalKey<HomeScreenState>();
  Map<String, dynamic>? _pendingRide;
  List<Map<String, dynamic>> regularRides = []; // Centralized regular rides list

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    print('MainScreen initialized'); // Debug print
    _screens = [
      HomeScreen(key: _homeScreenKey),
      const SearchRidesScreen(),
      PostRideScreen(onRidePosted: handleRidePosted),
      MyRidesScreen(key: _myRidesKey),
      const ProfileScreen(),
    ];
    print(
      'Screens initialized with MyRidesScreen key: $_myRidesKey, HomeScreen key: $_homeScreenKey',
    ); // Debug print
  }

  void setCurrentIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void handleRidePosted(Map<String, dynamic> ride) {
    print('handleRidePosted called with ride: $ride'); // Debug print

    // Update HomeScreen with the new ride
    final homeState = _homeScreenKey.currentState;
    if (homeState != null) {
      homeState.addPostedRide(ride);
      print('Ride added to HomeScreen successfully'); // Debug print
    } else {
      print('HomeScreenState is null'); // Debug print
    }

    // Update regularRides if the ride is regular
    if (ride['isRegular'] == true) {
      setState(() {
        if (!regularRides.any((r) => r['id'] == ride['id'])) {
          regularRides = List.from(regularRides)..add(ride);
          print('New regularRides length: ${regularRides.length}'); // Debug print
        }
      });
    }

    // Update MyRidesScreen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final myRidesState = _myRidesKey.currentState;
      print(
        'myRidesState after post frame callback: $myRidesState',
      ); // Debug print

      if (myRidesState != null) {
        myRidesState.addPostedRide(ride);
        print('Ride added successfully to MyRidesScreen'); // Debug print

        // Switch to My Rides tab
        setState(() {
          _currentIndex = 3;
        });

        // Clear any pending ride
        if (_pendingRide != null) {
          myRidesState.addPostedRide(_pendingRide!);
          _pendingRide = null;
        }

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ride posted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('myRidesState is null, storing ride as pending'); // Debug print
        _pendingRide = ride;

        // Switch to My Rides tab to initialize the state
        setState(() {
          _currentIndex = 3;
        });

        // Try again after switching tabs
        Future.delayed(const Duration(milliseconds: 100), () {
          final myRidesState = _myRidesKey.currentState;
          if (myRidesState != null && _pendingRide != null) {
            myRidesState.addPostedRide(_pendingRide!);
            _pendingRide = null;
            print('Pending ride added after tab switch'); // Debug print
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ride posted! Check My Rides tab.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    });
  }

  void handleRideBooked(Map<String, dynamic> ride, int seatsBooked) {
    print(
      'handleRideBooked called with ride: $ride and seats: $seatsBooked',
    ); // Debug print
    setState(() {
      _currentIndex = 3; // Switch to My Rides tab
      // Update regularRides if the ride is regular
      if (ride['isRegular'] == true) {
        final index = regularRides.indexWhere((r) => r['id'] == ride['id']);
        if (index != -1) {
          regularRides[index] = ride;
        } else {
          regularRides = List.from(regularRides)..add(ride);
        }
      }
    });
    final myRidesState = _myRidesKey.currentState;
    print('myRidesState: $myRidesState'); // Debug print
    if (myRidesState != null) {
      myRidesState.addBookedRide(ride, seatsBooked);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ride booked successfully!')),
      );
    } else {
      print('myRidesState is null'); // Debug print
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to book ride. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;

            // If switching to My Rides tab and there's a pending ride, add it
            if (index == 3 && _pendingRide != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final myRidesState = _myRidesKey.currentState;
                if (myRidesState != null) {
                  myRidesState.addPostedRide(_pendingRide!);
                  _pendingRide = null;
                  print(
                    'Pending ride added on My Rides tab selection',
                  ); // Debug print
                }
              });
            }
          });
        },
        selectedItemColor: Colors.purple[300],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Post'),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'My Rides',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}