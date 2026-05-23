import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'category_screen.dart';
import 'notification_screen.dart';
import 'notification_service.dart';
import 'messages_screen.dart';
import 'profile_screen.dart';
import 'car_details_screen.dart';

const Color _primary = Color(0xFF2B4C59);

class HomeScreen extends StatefulWidget {
  final bool isOffline;
  const HomeScreen({super.key, this.isOffline = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedCategoryIndex = -1;
  int _bottomNavIndex = 0;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isOnline = true;
  
  // Favorites
  List<String> _favoriteIds = [];
  bool _isLoadingFavorites = true;

  // Suggested cars list (will be shuffled on refresh)
  List<Map<String, dynamic>> _suggestedCars = [];

  // All available cars for suggestions
  final List<Map<String, dynamic>> _allSuggestedCars = [
    {'id': 'sports_1', 'name': 'BMW M8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/bmwmeight.png'},
    {'id': 'sports_2', 'name': 'Ford Mustang', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/fordmustang.png'},
    {'id': 'van_1', 'name': 'Hyundai Starex', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hyundaistarex.png'},
    {'id': 'van_2', 'name': 'Nissan Urvan', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissanurvan.png'},
    {'id': 'sedan_6', 'name': 'Toyota Vios', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota.png'},
    {'id': 'sedan_5', 'name': 'Honda City', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hondacity.png'},
    {'id': 'sedan_1', 'name': 'Kai Forte (Cerato)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/kai_forte.png'},
    {'id': 'sedan_2', 'name': 'Nissan Almera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_almera.png'},
    {'id': 'suv_1', 'name': 'Mitsubishi Montero Sport', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_suv.png'},
    {'id': 'suv_2', 'name': 'Toyota RAV4', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyotaravfour.png'},
    {'id': 'sports_3', 'name': 'Ferrari F8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ferrari_feight.png'},
    {'id': 'sports_4', 'name': 'Mazda MX-5 Miata', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazda_mx-five_miata.png'},
    {'id': 'pickup_1', 'name': 'RAM 1500', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ram_onefive.png'},
    {'id': 'pickup_2', 'name': 'Mitsubishi Strada (Triton)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_strada.png'},
    {'id': 'luxury_1', 'name': 'Porsche Panamera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/porsche_luxury.png'},
    {'id': 'luxury_2', 'name': 'Jaguar XJ', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/jaguar_luxury.png'},
  ];

  final List<String> _categories = [
    'SEDAN', 'SUV', 'SPORTS', 'PICKUP', 'VAN', 'LUXURY'
  ];

  // Car rental locations in Urdaneta City, Pangasinan
  final List<Map<String, dynamic>> _rentalLocations = [
    {'id': '1', 'name': 'Urdaneta Car Rental Hub', 'lat': 15.9761, 'lng': 120.5711, 'address': 'McArthur Highway, Urdaneta City', 'contact': '0912 345 6789', 'rating': 4.8, 'cars': ['Toyota Vios', 'Mitsubishi Mirage', 'Toyota Innova']},
    {'id': '2', 'name': 'Northbound Car Rental', 'lat': 15.9820, 'lng': 120.5740, 'address': 'Brgy. Nancamaliran East, Urdaneta City', 'contact': '0923 456 7890', 'rating': 4.6, 'cars': ['Honda City', 'Hyundai Accent', 'Toyota Fortuner']},
    {'id': '3', 'name': 'Pangasinan Rent-A-Car', 'lat': 15.9705, 'lng': 120.5685, 'address': 'Brgy. Anonas, Urdaneta City', 'contact': '0934 567 8901', 'rating': 4.9, 'cars': ['Ford Everest', 'Nissan Navara', 'Mitsubishi Montero']},
    {'id': '4', 'name': 'Urdaneta Express Rentals', 'lat': 15.9880, 'lng': 120.5780, 'address': 'Near Urdaneta Bus Terminal', 'contact': '0945 678 9012', 'rating': 4.5, 'cars': ['BMW M8', 'Mercedes Benz', 'Ford Mustang']},
    {'id': '5', 'name': 'Metro Urdaneta Car Rent', 'lat': 15.9645, 'lng': 120.5655, 'address': 'Brgy. San Vicente, Urdaneta City', 'contact': '0956 789 0123', 'rating': 4.7, 'cars': ['Toyota Hilux', 'Mitsubishi Strada', 'Nissan Urvan']},
    {'id': '6', 'name': 'Highway Rentals Urdaneta', 'lat': 15.9920, 'lng': 120.5810, 'address': 'McArthur Highway North', 'contact': '0967 890 1234', 'rating': 4.4, 'cars': ['Hyundai Starex', 'Toyota HiAce', 'Kia Carnival']},
  ];

  // All cars from all categories for search
  final List<Map<String, dynamic>> _allCars = [
    {'name': 'BMW M8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/bmwmeight.png', 'category': 'SPORTS', 'id': 'bmw_m8'},
    {'name': 'Ford Mustang', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/fordmustang.png', 'category': 'SPORTS', 'id': 'ford_mustang'},
    {'name': 'Hyundai Starex', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hyundaistarex.png', 'category': 'VAN', 'id': 'hyundai_starex'},
    {'name': 'Nissan Urvan', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissanurvan.png', 'category': 'VAN', 'id': 'nissan_urvan'},
    {'name': 'Toyota Vios', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota.png', 'category': 'SEDAN', 'id': 'toyota_vios'},
    {'name': 'Honda City', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hondacity.png', 'category': 'SEDAN', 'id': 'honda_city'},
    {'name': 'Kai Forte (Cerato)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/kai_forte.png', 'category': 'SEDAN', 'id': 'kai_forte'},
    {'name': 'Nissan Almera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_almera.png', 'category': 'SEDAN', 'id': 'nissan_almera'},
    {'name': 'Mazda 3', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazda_three.png', 'category': 'SEDAN', 'id': 'mazda_3'},
    {'name': 'Hyundai Accent', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hyundai_accent.png', 'category': 'SEDAN', 'id': 'hyundai_accent'},
    {'name': 'Mitsubishi Montero Sport', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_suv.png', 'category': 'SUV', 'id': 'mitsubishi_montero'},
    {'name': 'Toyota RAV4', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyotaravfour.png', 'category': 'SUV', 'id': 'toyota_rav4'},
    {'name': 'Nissan X-Trail', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissantrailx.png', 'category': 'SUV', 'id': 'nissan_xtrail'},
    {'name': 'Toyota Fortuner', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_suv.png', 'category': 'SUV', 'id': 'toyota_fortuner'},
    {'name': 'Mazda CX-5', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazdacx.png', 'category': 'SUV', 'id': 'mazda_cx5'},
    {'name': 'Ford Everest', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/fordeverest.png', 'category': 'SUV', 'id': 'ford_everest'},
    {'name': 'Ferrari F8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ferrari_feight.png', 'category': 'SPORTS', 'id': 'ferrari_f8'},
    {'name': 'Mazda MX-5 Miata', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazda_mx-five_miata.png', 'category': 'SPORTS', 'id': 'mazda_mx5'},
    {'name': 'Nissan GT-R', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_gt-r.png', 'category': 'SPORTS', 'id': 'nissan_gtr'},
    {'name': 'Lamborghini Huracan', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/lamborghini_huracán.png', 'category': 'SPORTS', 'id': 'lamborghini_huracan'},
    {'name': 'RAM 1500', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ram_onefive.png', 'category': 'PICKUP', 'id': 'ram_1500'},
    {'name': 'Mitsubishi Strada (Triton)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_strada.png', 'category': 'PICKUP', 'id': 'mitsubishi_strada'},
    {'name': 'Ford Ranger', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ford_ranger.png', 'category': 'PICKUP', 'id': 'ford_ranger'},
    {'name': 'Nissan Navara', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_navarav.png', 'category': 'PICKUP', 'id': 'nissan_navara'},
    {'name': 'Chevrolet Colorado', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/chevrolet_colorado.png', 'category': 'PICKUP', 'id': 'chevrolet_colorado'},
    {'name': 'Toyota Hilux', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_hilux.png', 'category': 'PICKUP', 'id': 'toyota_hilux'},
    {'name': 'Kai Carnival', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/kai_carnival_van.png', 'category': 'VAN', 'id': 'kai_carnival'},
    {'name': 'Suzuki Ertiga', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/suzuki_ertiga_van.png', 'category': 'VAN', 'id': 'suzuki_ertiga'},
    {'name': 'Toyota HiAce', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_hiace_van.png', 'category': 'VAN', 'id': 'toyota_hiace'},
    {'name': 'Maxus G10', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/maxus_gten_van.png', 'category': 'VAN', 'id': 'maxus_g10'},
    {'name': 'Porsche Panamera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/porsche_luxury.png', 'category': 'LUXURY', 'id': 'porsche_panamera'},
    {'name': 'Jaguar XJ', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/jaguar_luxury.png', 'category': 'LUXURY', 'id': 'jaguar_xj'},
    {'name': 'Lexus LS', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/lexus_luxury.png', 'category': 'LUXURY', 'id': 'lexus_ls'},
    {'name': 'Bentley Continental GT', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/bently_luxury.png', 'category': 'LUXURY', 'id': 'bentley_gt'},
    {'name': 'Rolls-Royce Ghost', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/royce_luxury.png', 'category': 'LUXURY', 'id': 'rolls_royce'},
    {'name': 'Audi A8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/audi_luxury.png', 'category': 'LUXURY', 'id': 'audi_a8'},
  ];

  List<Map<String, dynamic>> get _searchResults {
    if (_searchQuery.isEmpty) return [];
    final q = _searchQuery.toLowerCase();
    return _allCars.where((car) {
      final name = (car['name'] as String).toLowerCase();
      final category = (car['category'] as String).toLowerCase();
      return name.contains(q) || category.contains(q) ||
          q.split(' ').any((word) => word.isNotEmpty && name.contains(word));
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _isOnline = !widget.isOffline;
    _loadFavorites();
    _shuffleSuggestedCars();
    
    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isOnline = result != ConnectivityResult.none;
        });
      }
    });
  }

  void _shuffleSuggestedCars() {
    final List<Map<String, dynamic>> shuffled = List.from(_allSuggestedCars);
    shuffled.shuffle();
    setState(() {
      _suggestedCars = shuffled.take(6).toList();
    });
  }

  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoadingFavorites = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      setState(() {
        _favoriteIds = List<String>.from(doc.data()?['favorites'] ?? []);
        _isLoadingFavorites = false;
      });
    } catch (e) {
      setState(() => _isLoadingFavorites = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoadingFavorites = true;
    });
    await _loadFavorites();
    _shuffleSuggestedCars();
    setState(() {
      _isLoadingFavorites = false;
    });
  }

  Future<void> _toggleFavorite(String carId, String carName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please login to add favorites', style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    
    setState(() {
      if (_favoriteIds.contains(carId)) {
        _favoriteIds.remove(carId);
      } else {
        _favoriteIds.add(carId);
      }
    });

    try {
      if (_favoriteIds.contains(carId)) {
        await userRef.update({
          'favorites': FieldValue.arrayUnion([carId])
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added to favorites', style: GoogleFonts.poppins(fontSize: 13)),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        await userRef.update({
          'favorites': FieldValue.arrayRemove([carId])
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Removed from favorites', style: GoogleFonts.poppins(fontSize: 13)),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        if (_favoriteIds.contains(carId)) {
          _favoriteIds.remove(carId);
        } else {
          _favoriteIds.add(carId);
        }
      });
    }
  }

  bool _isFavorite(String carId) => _favoriteIds.contains(carId);

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _showOfflineMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('You are offline. Please check your internet connection.', 
          style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLocationDetails(Map<String, dynamic> location) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.location_on, color: _primary, size: 28),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          location['name'],
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
                        ),
                        Row(
                          children: [
                            Icon(Icons.star, size: 14, color: Colors.amber),
                            SizedBox(width: 4),
                            Text(
                              '${location['rating']}',
                              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 18, color: isDark ? Colors.white54 : Colors.grey.shade600),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      location['address'],
                      style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone_outlined, size: 18, color: isDark ? Colors.white54 : Colors.grey.shade600),
                  SizedBox(width: 8),
                  Text(
                    location['contact'],
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade700),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                'Available Cars:',
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: (location['cars'] as List).map((car) {
                  return Chip(
                    label: Text(car, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white : Colors.black87)),
                    backgroundColor: _primary.withOpacity(0.1),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final showOffline = !_isOnline || widget.isOffline;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomNav(context, showOffline),
      body: SafeArea(
        child: _isSearching ? _buildSearchView(context) : _buildHomeView(context, showOffline),
      ),
    );
  }

  Widget _buildHomeView(BuildContext context, bool offline) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: _primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(context),
            if (offline)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded, color: Colors.orange.shade600, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You are offline. Some features are unavailable.',
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.orange.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            _buildSearchBar(context),
            _buildMapSection(),
            _buildCategories(context, offline),
            if (!offline)
              _buildSuggestedCars(context)
            else
              _buildOfflineCarsPlaceholder(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineCarsPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Suggested For You', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: Column(
              children: [
                Icon(Icons.wifi_off_rounded, size: 48, color: isDark ? Colors.white30 : Colors.grey.shade300),
                const SizedBox(height: 12),
                Text('No internet connection', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400)),
                Text('Cars will load when you\'re back online', style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white38 : Colors.grey.shade300)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchView(BuildContext context) {
    final results = _searchResults;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchController.clear();
                  });
                  _searchFocus.unfocus();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)],
                  ),
                  child: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, color: _primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          autofocus: true,
                          cursorColor: _primary,
                          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                          decoration: InputDecoration(
                            hintText: 'Search your dream car.....',
                            hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () => setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Icon(Icons.close, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 18),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _searchQuery.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search, size: 60, color: isDark ? Colors.white30 : Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text('Search for a car', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white54 : Colors.grey.shade400)),
                    ],
                  ),
                )
              : results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_car, size: 60, color: isDark ? Colors.white30 : Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text('No cars found', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white54 : Colors.grey.shade400)),
                          Text('"$_searchQuery"', style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey.shade300)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final car = results[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CarDetailsScreen(
                                  car: {
                                    'name': car['name'],
                                    'price': car['price'],
                                    'rating': car['rating'],
                                    'image': car['image'],
                                  },
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 70,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: (car['image'] != null && car['image'] != '')
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.asset(
                                            car['image'],
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) => Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey, size: 28),
                                          ),
                                        )
                                      : Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey, size: 28),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(car['name'], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: _primary.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(car['category'], style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: _primary)),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(car['price'], style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white70 : Colors.black54)),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Icon(Icons.star, color: Colors.amber, size: 12),
                                          const SizedBox(width: 2),
                                          Text(car['rating'].toString(), style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.white70 : Colors.black54)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(12)),
                                  child: Text('Book Now', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset('assets/images/findrr.png', height: 45),
          StreamBuilder<int>(
            stream: NotificationService.getUnreadCountStream(),
            builder: (context, snapshot) {
              final unreadCount = snapshot.data ?? 0;
              return Stack(
                children: [
                  _topIconButton(context, Icons.notifications_none, onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()))
                      .then((_) => setState(() {}));
                  }),
                  if (unreadCount > 0)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _topIconButton(BuildContext context, IconData icon, {VoidCallback? onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Icon(icon, size: 18, color: isDark ? Colors.white : Colors.black87),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isSearching = true),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.search, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 20),
                    const SizedBox(width: 10),
                    Text('Search your dream car.....', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Icon(Icons.tune, color: isDark ? Colors.white : Colors.black87, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection() {
    final urdanetaCenter = LatLng(15.9761, 120.5711);
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 180,
          width: double.infinity,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: urdanetaCenter,
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.findr.app',
              ),
              MarkerLayer(
                markers: _rentalLocations.map((location) {
                  return Marker(
                    point: LatLng(location['lat'], location['lng']),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () {
                        _showLocationDetails(location);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _primary,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.location_on, color: Colors.white, size: 20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context, bool offline) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 0, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Categories', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)],
                ),
                child: Icon(Icons.tune, size: 18, color: _primary),
              ),
              ...List.generate(_categories.length, (index) {
                final isSelected = _selectedCategoryIndex == index;
                return GestureDetector(
                  onTap: () {
                    if (offline) {
                      _showOfflineMessage();
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CategoryScreen(initialCategory: index)),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Column(
                      children: [
                        Text(
                          _categories[index],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: offline ? Colors.grey.shade400 : (isSelected ? (isDark ? Colors.white : Colors.black) : (isDark ? Colors.white54 : Colors.grey.shade500)),
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 2,
                          width: isSelected ? 30 : 0,
                          decoration: BoxDecoration(
                            color: offline ? Colors.grey.shade400 : (isDark ? Colors.white : Colors.black),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildSuggestedCars(BuildContext context) {
    if (_isLoadingFavorites) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: _primary),
        ),
      );
    }
    
    if (_suggestedCars.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Suggested For You', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: _suggestedCars.length,
            itemBuilder: (context, index) => _buildCarCard(context, index),
          ),
        ],
      ),
    );
  }

  Widget _buildCarCard(BuildContext context, int index) {
    final car = _suggestedCars[index];
    final carId = car['id'] as String;
    final isFavorite = _isFavorite(carId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CarDetailsScreen(
              car: {
                'name': car['name'],
                'price': car['price'],
                'rating': car['rating'],
                'image': car['image'],
              },
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    car['image'],
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      height: 110,
                      color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                      child: Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 48),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      _toggleFavorite(carId, car['name']);
                    },
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : (isDark ? Colors.white54 : Colors.grey.shade400),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(car['name'], style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(car['price'], style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : Colors.black87)),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 12),
                              const SizedBox(width: 2),
                              Text(car['rating'].toString(), style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.white70 : Colors.black54)),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Book Now',
                          style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white),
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

  Widget _buildBottomNav(BuildContext context, bool offline) {
    final allNavItems = [
      {'icon': Icons.home_rounded, 'label': 'Home', 'index': 0},
      {'icon': Icons.chat_bubble_outline, 'label': 'Message', 'index': 1},
      {'icon': Icons.person_outline, 'label': 'Profile', 'index': 2},
    ];
    
    final navItems = offline 
        ? allNavItems.where((item) => item['index'] == 0).toList()
        : allNavItems;
    
    if (offline && _bottomNavIndex != 0) {
      _bottomNavIndex = 0;
    }
    
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: navItems.map((item) {
          final index = item['index'] as int;
          final isSelected = _bottomNavIndex == index;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (index == 1) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen()))
                    .then((_) => setState(() {}));
                } else if (index == 2) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))
                    .then((_) => setState(() {}));
                } else {
                  setState(() => _bottomNavIndex = index);
                }
              },
              child: SizedBox(
                height: 70,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  transform: Matrix4.translationValues(0, isSelected ? -10 : 0, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        width: isSelected ? 52 : 40,
                        height: isSelected ? 52 : 40,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          shape: BoxShape.circle,
                          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))] : [],
                        ),
                        child: Icon(item['icon'] as IconData, 
                          color: isSelected ? _primary : Colors.white.withOpacity(0.6), 
                          size: isSelected ? 26 : 22),
                      ),
                      const SizedBox(height: 2),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        child: Text(item['label'] as String),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}