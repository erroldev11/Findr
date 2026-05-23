import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'car_details_screen.dart';

const Color _primary = Color(0xFF2B4C59);

// All cars data (same as CategoryScreen para consistent)
final Map<String, List<Map<String, dynamic>>> _allCarsByCategory = {
  'SEDAN': [
    {'id': 'sedan_1', 'name': 'Kai Forte (Cerato)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/kai_forte.png'},
    {'id': 'sedan_2', 'name': 'Nissan Almera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_almera.png'},
    {'id': 'sedan_3', 'name': 'Mazda 3', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazda_three.png'},
    {'id': 'sedan_4', 'name': 'Hyundai Accent', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hyundai_accent.png'},
    {'id': 'sedan_5', 'name': 'Honda City', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hondacity.png'},
    {'id': 'sedan_6', 'name': 'Toyota Vios', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota.png'},
  ],
  'SUV': [
    {'id': 'suv_1', 'name': 'Mitsubishi Montero Sport', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_suv.png'},
    {'id': 'suv_2', 'name': 'Toyota RAV4', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyotaravfour.png'},
    {'id': 'suv_3', 'name': 'Nissan X-Trail', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissantrailx.png'},
    {'id': 'suv_4', 'name': 'Toyota Fortuner', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_suv.png'},
    {'id': 'suv_5', 'name': 'Mazda CX-5', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazdacx.png'},
    {'id': 'suv_6', 'name': 'Ford Everest', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/fordeverest.png'},
  ],
  'SPORTS': [
    {'id': 'sports_1', 'name': 'BMW M8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/bmwmeight.png'},
    {'id': 'sports_2', 'name': 'Ford Mustang', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/fordmustang.png'},
    {'id': 'sports_3', 'name': 'Ferrari F8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ferrari_feight.png'},
    {'id': 'sports_4', 'name': 'Mazda MX-5 Miata', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mazda_mx-five_miata.png'},
    {'id': 'sports_5', 'name': 'Nissan GT-R', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_gt-r.png'},
    {'id': 'sports_6', 'name': 'Lamborghini Huracan', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/lamborghini_huracán.png'},
  ],
  'PICKUP': [
    {'id': 'pickup_1', 'name': 'RAM 1500', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ram_onefive.png'},
    {'id': 'pickup_2', 'name': 'Mitsubishi Strada (Triton)', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/mitsubishi_strada.png'},
    {'id': 'pickup_3', 'name': 'Ford Ranger', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/ford_ranger.png'},
    {'id': 'pickup_4', 'name': 'Nissan Navara', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissan_navarav.png'},
    {'id': 'pickup_5', 'name': 'Chevrolet Colorado', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/chevrolet_colorado.png'},
    {'id': 'pickup_6', 'name': 'Toyota Hilux', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_hilux.png'},
  ],
  'VAN': [
    {'id': 'van_1', 'name': 'Hyundai Starex', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/hyundaistarex.png'},
    {'id': 'van_2', 'name': 'Nissan Urvan', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/nissanurvan.png'},
    {'id': 'van_3', 'name': 'Kai Carnival', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/kai_carnival_van.png'},
    {'id': 'van_4', 'name': 'Suzuki Ertiga', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/suzuki_ertiga_van.png'},
    {'id': 'van_5', 'name': 'Toyota HiAce', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/toyota_hiace_van.png'},
    {'id': 'van_6', 'name': 'Maxus G10', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/maxus_gten_van.png'},
  ],
  'LUXURY': [
    {'id': 'luxury_1', 'name': 'Porsche Panamera', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/porsche_luxury.png'},
    {'id': 'luxury_2', 'name': 'Jaguar XJ', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/jaguar_luxury.png'},
    {'id': 'luxury_3', 'name': 'Lexus LS', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/lexus_luxury.png'},
    {'id': 'luxury_4', 'name': 'Bentley Continental GT', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/bently_luxury.png'},
    {'id': 'luxury_5', 'name': 'Rolls-Royce Ghost', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/royce_luxury.png'},
    {'id': 'luxury_6', 'name': 'Audi A8', 'price': '\$120/Day', 'rating': 5.0, 'image': 'assets/images/audi_luxury.png'},
  ],
};

class FavoriteCarsScreen extends StatefulWidget {
  const FavoriteCarsScreen({super.key});

  @override
  State<FavoriteCarsScreen> createState() => _FavoriteCarsScreenState();
}

class _FavoriteCarsScreenState extends State<FavoriteCarsScreen> {
  List<String> _favoriteIds = [];
  List<Map<String, dynamic>> _favoriteCars = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      final favorites = List<String>.from(doc.data()?['favorites'] ?? []);
      
      final List<Map<String, dynamic>> favoriteCarsList = [];
      
      for (String carId in favorites) {
        bool found = false;
        for (var category in _allCarsByCategory.values) {
          for (var car in category) {
            if (car['id'] == carId) {
              favoriteCarsList.add(car);
              found = true;
              break;
            }
          }
          if (found) break;
        }
      }
      
      setState(() {
        _favoriteIds = favorites;
        _favoriteCars = favoriteCarsList;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading favorites: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFromFavorites(String carId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      
      await userRef.update({
        'favorites': FieldValue.arrayRemove([carId])
      });
      
      setState(() {
        _favoriteIds.remove(carId);
        _favoriteCars.removeWhere((car) => car['id'] == carId);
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing from favorites', style: GoogleFonts.poppins(fontSize: 13)),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Favorite Cars',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : _favoriteCars.isEmpty
              ? _buildEmpty(isDark)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _favoriteCars.length,
                  itemBuilder: (context, index) {
                    final car = _favoriteCars[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CarDetailsScreen(car: car),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60, height: 60,
                              decoration: BoxDecoration(
                                color: _primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: car['image'] != null && car['image'] != ''
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        car['image'],
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(Icons.directions_car, color: _primary, size: 30),
                                      ),
                                    )
                                  : const Icon(Icons.directions_car, color: _primary, size: 30),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    car['name'] ?? 'Unknown Car',
                                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    car['price'] ?? '₱0/Day',
                                    style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${car['rating'] ?? 4.5}',
                                        style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white70 : Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.favorite, color: Colors.red, size: 24),
                              onPressed: () => _removeFromFavorites(car['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 64, color: isDark ? Colors.white30 : Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No favorite cars yet',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : Colors.grey.shade400),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart icon on any car to add to favorites',
            style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey.shade400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}