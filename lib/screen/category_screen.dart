import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'car_details_screen.dart';

const Color _primary = Color(0xFF2B4C59);

class CategoryScreen extends StatefulWidget {
  final int initialCategory;
  const CategoryScreen({super.key, this.initialCategory = 0});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late int _selectedCategoryIndex;
  List<String> _favoriteIds = [];
  bool _isLoadingFavorites = true;

  final List<String> _categories = [
    'SEDAN', 'SUV', 'SPORTS', 'PICKUP', 'VAN', 'LUXURY'
  ];

  final Map<String, List<Map<String, dynamic>>> _carsByCategory = {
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

  @override
  void initState() {
    super.initState();
    _selectedCategoryIndex = widget.initialCategory;
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoadingFavorites = false);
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
      print('Error loading favorites: $e');
      setState(() => _isLoadingFavorites = false);
    }
  }

  Future<void> _toggleFavorite(String carId) async {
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving favorite', style: GoogleFonts.poppins(fontSize: 13)),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  bool _isFavorite(String carId) => _favoriteIds.contains(carId);

  List<Map<String, dynamic>> get _currentCars =>
      _carsByCategory[_categories[_selectedCategoryIndex]] ?? [];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(),
            _buildHeader(),
            _buildCategoryTabs(),
            const SizedBox(height: 12),
            Expanded(child: _buildCarGrid()),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset('assets/images/findrr.png', height: 45),
          Row(
            children: [
              _topIconButton(Icons.search),
              const SizedBox(width: 8),
              _topIconButton(Icons.notifications_none),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topIconButton(IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Icon(icon, size: 18, color: isDark ? Colors.white : Colors.black87),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Text('Categories', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
              onTap: () => setState(() => _selectedCategoryIndex = index),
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
                        color: isSelected ? (isDark ? Colors.white : Colors.black) : (isDark ? Colors.white54 : Colors.grey.shade500),
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 2,
                      width: isSelected ? 30 : 0,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white : Colors.black, 
                        borderRadius: BorderRadius.circular(2)
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCarGrid() {
    if (_isLoadingFavorites) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: _currentCars.length,
      itemBuilder: (context, index) => _buildCarCard(index),
    );
  }

  Widget _buildCarCard(int index) {
    final car = _currentCars[index];
    final carId = car['id'] as String;
    final isFavorite = _isFavorite(carId);
    final hasImage = car['image'] != null && car['image'] != '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CarDetailsScreen(car: car)),
      ),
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
                  child: hasImage
                      ? Image.asset(
                          car['image'],
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            height: 110,
                            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                            child: Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 48),
                          ),
                        )
                      : Container(
                          height: 110,
                          width: double.infinity,
                          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                          child: Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 48),
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(carId),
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
                  Text(car['name'], style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black), maxLines: 1, overflow: TextOverflow.ellipsis),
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
                        decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(12)),
                        child: Text('Book Now', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white)),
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