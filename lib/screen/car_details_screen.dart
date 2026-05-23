import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'booking_details.dart';
import 'all_reviews_screen.dart';

const Color _detailPrimary = Color(0xFF2B4C59);

// ─── Car specs database with pickup locations ─────────────────────
final Map<String, Map<String, dynamic>> carSpecs = {
  'Kai Forte (Cerato)': {
    'capacity': '5 Persons', 
    'engine': '147 HP', 
    'maxSpeed': '210 km/h', 
    'advance': 'Lane Assist, Parking Sensors, Cruise Control', 
    'fuel': 'Gasoline', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Nissan Almera': {
    'capacity': '5 Persons', 
    'engine': '99 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Intelligent Forward Collision Warning', 
    'fuel': 'Gasoline', 
    'owner': 'Sofia Lim', 
    'ownerColor': 0xFFB5651D,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Mazda 3': {
    'capacity': '5 Persons', 
    'engine': '186 HP', 
    'maxSpeed': '215 km/h', 
    'advance': 'Adaptive Cruise Control, Lane Keep Assist', 
    'fuel': 'Gasoline', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Hyundai Accent': {
    'capacity': '5 Persons', 
    'engine': '120 HP', 
    'maxSpeed': '190 km/h', 
    'advance': 'Rear Camera, Stability Control', 
    'fuel': 'Gasoline', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
  'Honda City': {
    'capacity': '5 Persons', 
    'engine': '119 HP', 
    'maxSpeed': '190 km/h', 
    'advance': 'Honda Sensing, Lane Assist', 
    'fuel': 'Gasoline', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Toyota Vios': {
    'capacity': '5 Persons', 
    'engine': '106 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'ABS, Parking Sensors, Airbags', 
    'fuel': 'Gasoline', 
    'owner': 'Sofia Lim', 
    'ownerColor': 0xFFB5651D,
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
    'pickupAddress': 'Brgy. Anonas, Urdaneta City'
  },
  'Mitsubishi Montero Sport': {
    'capacity': '7 Persons', 
    'engine': '178 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Blind Spot Warning, Hill Assist', 
    'fuel': 'Diesel', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Toyota RAV4': {
    'capacity': '5 Persons', 
    'engine': '203 HP', 
    'maxSpeed': '200 km/h', 
    'advance': 'Toyota Safety Sense', 
    'fuel': 'Gasoline / Hybrid', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Nissan X-Trail': {
    'capacity': '7 Persons', 
    'engine': '181 HP', 
    'maxSpeed': '200 km/h', 
    'advance': 'ProPilot Assist', 
    'fuel': 'Gasoline / Hybrid', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
  'Toyota Fortuner': {
    'capacity': '7 Persons', 
    'engine': '201 HP', 
    'maxSpeed': '190 km/h', 
    'advance': 'Hill Assist, Traction Control', 
    'fuel': 'Diesel', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Mazda CX-5': {
    'capacity': '5 Persons', 
    'engine': '187 HP', 
    'maxSpeed': '200 km/h', 
    'advance': 'i-Activsense Safety System', 
    'fuel': 'Gasoline', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Ford Everest': {
    'capacity': '7 Persons', 
    'engine': '210 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Terrain Management System', 
    'fuel': 'Diesel', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'BMW M8': {
    'capacity': '4 Persons', 
    'engine': '617 HP', 
    'maxSpeed': '305 km/h', 
    'advance': 'Launch Control, Adaptive Suspension', 
    'fuel': 'Gasoline', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'Ford Mustang': {
    'capacity': '4 Persons', 
    'engine': '450 HP', 
    'maxSpeed': '250 km/h', 
    'advance': 'Track Apps, Drive Modes', 
    'fuel': 'Gasoline', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Ferrari F8': {
    'capacity': '2 Persons', 
    'engine': '710 HP', 
    'maxSpeed': '340 km/h', 
    'advance': 'Ferrari Dynamic Enhancer', 
    'fuel': 'Gasoline', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Mazda MX-5 Miata': {
    'capacity': '2 Persons', 
    'engine': '181 HP', 
    'maxSpeed': '220 km/h', 
    'advance': 'Sport Mode, Stability Control', 
    'fuel': 'Gasoline', 
    'owner': 'Sofia Lim', 
    'ownerColor': 0xFFB5651D,
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
    'pickupAddress': 'Brgy. Anonas, Urdaneta City'
  },
  'Nissan GT-R': {
    'capacity': '4 Persons', 
    'engine': '565 HP', 
    'maxSpeed': '315 km/h', 
    'advance': 'ATTESA AWD System', 
    'fuel': 'Gasoline', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'Lamborghini Huracan': {
    'capacity': '2 Persons', 
    'engine': '631 HP', 
    'maxSpeed': '325 km/h', 
    'advance': 'Launch Control, Driving Modes', 
    'fuel': 'Gasoline', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'RAM 1500': {
    'capacity': '5 Persons', 
    'engine': '395 HP', 
    'maxSpeed': '175 km/h', 
    'advance': 'Trailer Assist, Off-Road Mode', 
    'fuel': 'Gasoline', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
  'Mitsubishi Strada (Triton)': {
    'capacity': '5 Persons', 
    'engine': '178 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Super Select 4WD', 
    'fuel': 'Diesel', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Ford Ranger': {
    'capacity': '5 Persons', 
    'engine': '210 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Terrain Management System', 
    'fuel': 'Diesel', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Nissan Navara': {
    'capacity': '5 Persons', 
    'engine': '187 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Intelligent Around View Monitor', 
    'fuel': 'Diesel', 
    'owner': 'Sofia Lim', 
    'ownerColor': 0xFFB5651D,
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
    'pickupAddress': 'Brgy. Anonas, Urdaneta City'
  },
  'Chevrolet Colorado': {
    'capacity': '5 Persons', 
    'engine': '181 HP', 
    'maxSpeed': '175 km/h', 
    'advance': 'Hill Descent Control', 
    'fuel': 'Diesel', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'Toyota Hilux': {
    'capacity': '5 Persons', 
    'engine': '201 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Traction Control, Hill Assist', 
    'fuel': 'Diesel', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
  'Hyundai Starex': {
    'capacity': '12 Persons', 
    'engine': '175 HP', 
    'maxSpeed': '170 km/h', 
    'advance': 'Dual Air Conditioning', 
    'fuel': 'Diesel', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Nissan Urvan': {
    'capacity': '15 Persons', 
    'engine': '127 HP', 
    'maxSpeed': '160 km/h', 
    'advance': 'Rear Parking Sensors', 
    'fuel': 'Diesel', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Kai Carnival': {
    'capacity': '7–8 Persons', 
    'engine': '290 HP', 
    'maxSpeed': '190 km/h', 
    'advance': 'Smart Cruise Control', 
    'fuel': 'Gasoline / Diesel', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Suzuki Ertiga': {
    'capacity': '7 Persons', 
    'engine': '103 HP', 
    'maxSpeed': '180 km/h', 
    'advance': 'Stability Control', 
    'fuel': 'Gasoline', 
    'owner': 'Sofia Lim', 
    'ownerColor': 0xFFB5651D,
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
    'pickupAddress': 'Brgy. Anonas, Urdaneta City'
  },
  'Toyota HiAce': {
    'capacity': '15 Persons', 
    'engine': '176 HP', 
    'maxSpeed': '160 km/h', 
    'advance': 'ABS, Airbags', 
    'fuel': 'Diesel', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
  'Maxus G10': {
    'capacity': '9 Persons', 
    'engine': '221 HP', 
    'maxSpeed': '180 km/h', 
    'advance': '360° Camera', 
    'fuel': 'Gasoline / Diesel', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'Porsche Panamera': {
    'capacity': '4 Persons', 
    'engine': '325 HP', 
    'maxSpeed': '270 km/h', 
    'advance': 'Adaptive Air Suspension', 
    'fuel': 'Gasoline / Hybrid', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Jaguar XJ': {
    'capacity': '5 Persons', 
    'engine': '340 HP', 
    'maxSpeed': '250 km/h', 
    'advance': 'Adaptive Dynamics', 
    'fuel': 'Gasoline', 
    'owner': 'Luis Garcia', 
    'ownerColor': 0xFFC0392B,
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
    'pickupAddress': 'McArthur Highway North, Urdaneta City'
  },
  'Lexus LS': {
    'capacity': '5 Persons', 
    'engine': '416 HP', 
    'maxSpeed': '250 km/h', 
    'advance': 'Lexus Safety System+', 
    'fuel': 'Hybrid', 
    'owner': 'Marco Reyes', 
    'ownerColor': 0xFF5C8A6E,
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
    'pickupAddress': 'McArthur Highway, Urdaneta City'
  },
  'Bentley Continental GT': {
    'capacity': '4 Persons', 
    'engine': '542 HP', 
    'maxSpeed': '318 km/h', 
    'advance': 'Dynamic Ride System', 
    'fuel': 'Gasoline', 
    'owner': 'Carlos Mendoza', 
    'ownerColor': 0xFF2B4C59,
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City'
  },
  'Rolls-Royce Ghost': {
    'capacity': '5 Persons', 
    'engine': '563 HP', 
    'maxSpeed': '250 km/h', 
    'advance': 'Magic Carpet Ride Suspension', 
    'fuel': 'Gasoline', 
    'owner': 'James Santos', 
    'ownerColor': 0xFF2B6CB0,
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City'
  },
  'Audi A8': {
    'capacity': '5 Persons', 
    'engine': '335 HP', 
    'maxSpeed': '250 km/h', 
    'advance': 'Quattro AWD System', 
    'fuel': 'Gasoline / Hybrid', 
    'owner': 'Dana Cruz', 
    'ownerColor': 0xFF7B5EA7,
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City'
  },
};

class CarDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> car;
  const CarDetailsScreen({super.key, required this.car});

  @override
  State<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends State<CarDetailsScreen> {
  final _reviewController = TextEditingController();
  double _selectedRating = 5.0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please login to leave a review', style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    if (_reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please write a review', style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final username = userDoc.data()?['username'] ?? 'Anonymous';

      await FirebaseFirestore.instance.collection('reviews').add({
        'carName': widget.car['name'],
        'userId': user.uid,
        'username': username,
        'rating': _selectedRating,
        'comment': _reviewController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _reviewController.clear();
      setState(() => _selectedRating = 5.0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Review submitted! 🎉', style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: _detailPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error submitting review', style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final specs = carSpecs[widget.car['name']] ?? {
      'capacity': '5 Persons', 'engine': 'N/A', 'maxSpeed': 'N/A',
      'advance': 'N/A', 'fuel': 'N/A', 'owner': 'Unknown', 'ownerColor': 0xFF2B4C59,
      'pickupLat': 15.9761, 'pickupLng': 120.5711, 'pickupAddress': 'Urdaneta City, Pangasinan'
    };

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      bottomNavigationBar: _buildBookNowBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              _buildCarImage(),
              _buildCarInfo(),
              _buildOwnerSection(specs),
              _buildCarFeatures(specs),
              _buildMapSection(specs),
              _buildReviewsSection(),
              _buildLeaveReview(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(width: 36, height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 22),
            ),
          ),
          const Spacer(),
          Text('Car Details', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _buildCarImage() {
    final hasImage = widget.car['image'] != null && widget.car['image'] != '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 220, width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade100, 
        borderRadius: BorderRadius.circular(20)
      ),
      child: hasImage
          ? ClipRRect(borderRadius: BorderRadius.circular(20),
              child: Image.asset(widget.car['image'], fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 80)))
          : Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 80),
    );
  }

  Widget _buildCarInfo() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.car['name'], style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 4),
            Text(widget.car['price'], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : Colors.black54)),
          ]),
          Row(children: [
            const Icon(Icons.star, color: Colors.amber, size: 18),
            const SizedBox(width: 4),
            Text('${widget.car['rating']}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
            Text(' (100+)', style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.white54 : Colors.black45)),
          ]),
        ],
      ),
    );
  }

  Widget _buildOwnerSection(Map<String, dynamic> specs) {
    final ownerName = specs['owner'] as String;
    final ownerColor = Color(specs['ownerColor'] as int);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(width: 42, height: 42,
            decoration: BoxDecoration(shape: BoxShape.circle, color: ownerColor),
            child: Center(child: Text(ownerName[0], style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(ownerName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
              const SizedBox(width: 4),
              const Icon(Icons.verified, color: Colors.blue, size: 16),
            ]),
            Text('Car Owner', style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white54 : Colors.black45)),
          ]),
          const Spacer(),
          Container(width: 38, height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)]),
            child: Icon(Icons.call_outlined, color: _detailPrimary, size: 18),
          ),
          const SizedBox(width: 10),
          Container(width: 38, height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)]),
            child: Icon(Icons.more_horiz, color: _detailPrimary, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildCarFeatures(Map<String, dynamic> specs) {
    final features = [
      {'icon': Icons.chair_outlined, 'label': 'Capacity', 'value': specs['capacity']},
      {'icon': Icons.speed_outlined, 'label': 'Engine Out', 'value': specs['engine']},
      {'icon': Icons.flash_on_outlined, 'label': 'Max Speed', 'value': specs['maxSpeed']},
      {'icon': Icons.local_gas_station_outlined, 'label': 'Fuel Type', 'value': specs['fuel']},
      {'icon': Icons.smart_toy_outlined, 'label': 'Advance', 'value': specs['advance']},
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Car Features', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.0),
            itemCount: features.length,
            itemBuilder: (context, index) {
              final f = features[index];
              return Container(
                decoration: BoxDecoration(color: isDark ? Colors.grey.shade800 : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(f['icon'] as IconData, color: isDark ? Colors.white70 : Colors.black54, size: 18),
                  const SizedBox(height: 2),
                  Text(f['label'] as String, style: GoogleFonts.poppins(fontSize: 8, color: isDark ? Colors.white54 : Colors.black45), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Flexible(child: Text(f['value'] as String, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis)),
                ]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(Map<String, dynamic> specs) {
    final pickupLat = specs['pickupLat'] ?? 15.9761;
    final pickupLng = specs['pickupLng'] ?? 120.5711;
    final pickupAddress = specs['pickupAddress'] ?? 'Urdaneta City, Pangasinan';
    final pickupLocation = LatLng(pickupLat, pickupLng);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pickup Location', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
              Text('View on Map', style: GoogleFonts.poppins(fontSize: 11, color: _detailPrimary)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: pickupLocation,
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.findr.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pickupLocation,
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _detailPrimary,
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
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: isDark ? Colors.white54 : Colors.grey.shade500),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  pickupAddress,
                  style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white70 : Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('reviews')
                .where('carName', isEqualTo: widget.car['name'])
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Column(
                  children: [
                    Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      'Error loading reviews',
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.redAccent),
                    ),
                  ],
                );
              }

              final allReviews = snapshot.data?.docs ?? [];
              
              final reviews = allReviews.toList()
                ..sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aDate = aData['createdAt'] as Timestamp?;
                  final bDate = bData['createdAt'] as Timestamp?;
                  if (aDate == null && bDate == null) return 0;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;
                  return bDate.toDate().compareTo(aDate.toDate());
                });
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reviews (${reviews.length})', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AllReviewsScreen(carName: widget.car['name']),
                            ),
                          );
                        },
                        child: Text(
                          'See All',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _detailPrimary
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (reviews.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50, 
                        borderRadius: BorderRadius.circular(14), 
                        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200)
                      ),
                      child: Column(children: [
                        Icon(Icons.rate_review_outlined, color: isDark ? Colors.white30 : Colors.grey.shade300, size: 40),
                        const SizedBox(height: 8),
                        Text('No reviews yet', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400)),
                        Text('Be the first to review!', style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white38 : Colors.grey.shade300)),
                      ]),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: reviews.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Container(
                            width: 210,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50, 
                              borderRadius: BorderRadius.circular(14), 
                              border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200)
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Container(width: 32, height: 32,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: _detailPrimary.withOpacity(0.15)),
                                  child: Center(child: Text((data['username'] ?? 'A')[0], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: _detailPrimary))),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  Text(data['username'] ?? 'Anonymous', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
                                  Row(children: [
                                    Text('${data['rating'] ?? 5}', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 2),
                                    const Icon(Icons.star, color: Colors.amber, size: 12),
                                  ]),
                                ])),
                              ]),
                              const SizedBox(height: 8),
                              Text(data['comment'] ?? '', style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.white70 : Colors.black54), maxLines: 3, overflow: TextOverflow.ellipsis),
                            ]),
                          );
                        }).toList(),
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

  Widget _buildLeaveReview() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Leave a Review', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),

          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => setState(() => _selectedRating = index + 1.0),
                child: Icon(
                  index < _selectedRating ? Icons.star : Icons.star_border,
                  color: Colors.amber, size: 32,
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            ),
            child: TextField(
              controller: _reviewController,
              maxLines: 3,
              cursorColor: _detailPrimary,
              style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: 'Write your review here...',
                hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(backgroundColor: _detailPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
              child: _isSubmitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Submit Review', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookNowBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SizedBox(
        width: double.infinity, height: 54,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingDetailsScreen(car: widget.car))),
          icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
          label: Text('Book Now', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: _detailPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
        ),
      ),
    );
  }
}