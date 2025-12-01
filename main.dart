import 'package:flutter/material.dart';

void main() {
  runApp(const ParkEasyApp());
}

/// Root app with basic "fake" authentication and in-memory bookings.
/// No Firebase needed, so it runs in FlutLab with just this file + pubspec.
class ParkEasyApp extends StatefulWidget {
  const ParkEasyApp({super.key});

  @override
  State<ParkEasyApp> createState() => _ParkEasyAppState();
}

class _ParkEasyAppState extends State<ParkEasyApp> {
  bool _isLoggedIn = false;
  String _userEmail = '';
  final List<Booking> _bookings = [];

  void _handleLogin(String email) {
    setState(() {
      _isLoggedIn = true;
      _userEmail = email;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
      _userEmail = '';
      _bookings.clear();
    });
  }

  void _addBooking(ParkingSpot spot, int hours) {
    setState(() {
      _bookings.add(
        Booking(
          spot: spot,
          hours: hours,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkEasy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: _isLoggedIn
          ? HomeScreen(
              userEmail: _userEmail,
              bookings: _bookings,
              onCreateBooking: _addBooking,
              onLogout: _handleLogout,
            )
          : LoginScreen(onLogin: _handleLogin),
    );
  }
}

/// Simple model for a parking spot.
class ParkingSpot {
  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final double pricePerHour;
  final int availableSpots;

  const ParkingSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.pricePerHour,
    required this.availableSpots,
  });
}

/// Simple booking model.
class Booking {
  final ParkingSpot spot;
  final int hours;
  final DateTime createdAt;

  Booking({
    required this.spot,
    required this.hours,
    required this.createdAt,
  });

  double get totalPrice => hours * spot.pricePerHour;
}

/// Fake login screen (simulating Firebase Auth).
class LoginScreen extends StatefulWidget {
  final void Function(String email) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onLogin(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_parking, size: 72),
                const SizedBox(height: 16),
                Text(
                  'ParkEasy',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Find and reserve parking in seconds.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 4) {
                            return 'Password too short';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submit,
                          child: const Text('Login'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Main screen with bottom navigation: Nearby Parking + My Bookings.
class HomeScreen extends StatefulWidget {
  final String userEmail;
  final List<Booking> bookings;
  final void Function(ParkingSpot spot, int hours) onCreateBooking;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.userEmail,
    required this.bookings,
    required this.onCreateBooking,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Fake parking spots (in a real app these would be loaded from backend + GPS).
  final List<ParkingSpot> _spots = const [
    ParkingSpot(
      id: '1',
      name: 'City Center Parking',
      address: 'Main Street 21',
      distanceKm: 0.3,
      pricePerHour: 5.0,
      availableSpots: 8,
    ),
    ParkingSpot(
      id: '2',
      name: 'Mall Underground Parking',
      address: 'Sunrise Mall, B1',
      distanceKm: 1.1,
      pricePerHour: 7.5,
      availableSpots: 3,
    ),
    ParkingSpot(
      id: '3',
      name: 'Open Lot Near Park',
      address: 'Green Park Road',
      distanceKm: 0.8,
      pricePerHour: 3.5,
      availableSpots: 15,
    ),
  ];

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openSpotDetails(ParkingSpot spot) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpotDetailScreen(
          spot: spot,
          onConfirmBooking: (hours) {
            widget.onCreateBooking(spot, hours);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Parking booked successfully!')),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      NearbyParkingScreen(
        spots: _spots,
        onSelectSpot: _openSpotDetails,
      ),
      BookingsScreen(bookings: widget.bookings),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ParkEasy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Logged in as: ${widget.userEmail}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onNavTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Nearby',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark),
            label: 'My Bookings',
          ),
        ],
      ),
    );
  }
}

/// Shows nearby parking spots in a list.
class NearbyParkingScreen extends StatelessWidget {
  final List<ParkingSpot> spots;
  final void Function(ParkingSpot spot) onSelectSpot;

  const NearbyParkingScreen({
    super.key,
    required this.spots,
    required this.onSelectSpot,
  });

  @override
  Widget build(BuildContext context) {
    if (spots.isEmpty) {
      return const Center(
        child: Text('No parking spots found nearby.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: spots.length,
      itemBuilder: (context, index) {
        final spot = spots[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.local_parking),
            title: Text(spot.name),
            subtitle: Text(
              '${spot.address}\n'
              '${spot.distanceKm.toStringAsFixed(1)} km • '
              '${spot.availableSpots} spots open',
            ),
            isThreeLine: true,
            // FIXED TRAILING: wrap Column in FittedBox to avoid overflow
            trailing: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SAR ${spot.pricePerHour.toStringAsFixed(1)}/hr',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: () => onSelectSpot(spot),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Book',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Booking details for a specific spot.
class SpotDetailScreen extends StatefulWidget {
  final ParkingSpot spot;
  final void Function(int hours) onConfirmBooking;

  const SpotDetailScreen({
    super.key,
    required this.spot,
    required this.onConfirmBooking,
  });

  @override
  State<SpotDetailScreen> createState() => _SpotDetailScreenState();
}

class _SpotDetailScreenState extends State<SpotDetailScreen> {
  int _selectedHours = 1;

  @override
  Widget build(BuildContext context) {
    final totalPrice = _selectedHours * widget.spot.pricePerHour;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.spot.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.place),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.spot.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.directions_walk),
                const SizedBox(width: 8),
                Text(
                  '${widget.spot.distanceKm.toStringAsFixed(1)} km away',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.local_parking),
                const SizedBox(width: 8),
                Text(
                  '${widget.spot.availableSpots} spots available',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Select duration (hours)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButton<int>(
              value: _selectedHours,
              items: const [
                DropdownMenuItem(value: 1, child: Text('1 hour')),
                DropdownMenuItem(value: 2, child: Text('2 hours')),
                DropdownMenuItem(value: 3, child: Text('3 hours')),
                DropdownMenuItem(value: 4, child: Text('4 hours')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedHours = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Price per hour: SAR ${widget.spot.pricePerHour.toStringAsFixed(1)}',
            ),
            const SizedBox(height: 4),
            Text(
              'Total: SAR ${totalPrice.toStringAsFixed(1)}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onConfirmBooking(_selectedHours);
                  Navigator.of(context).pop();
                },
                child: const Text('Confirm Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows all bookings made by the user (in-memory only).
class BookingsScreen extends StatelessWidget {
  final List<Booking> bookings;

  const BookingsScreen({super.key, required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(
        child: Text('No bookings yet. Book a spot to see it here.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.directions_car),
            title: Text(booking.spot.name),
            subtitle: Text(
              'Hours: ${booking.hours}\n'
              'Total: SAR ${booking.totalPrice.toStringAsFixed(1)}\n'
              'Booked at: ${booking.createdAt}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
