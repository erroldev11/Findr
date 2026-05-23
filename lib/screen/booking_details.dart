import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment.dart';

const Color _primary = Color(0xFF2B4C59);

// Car specs with pickup locations
final Map<String, Map<String, dynamic>> _carSpecs = {
  'Kai Forte (Cerato)': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Nissan Almera': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Mazda 3': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Hyundai Accent': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
  'Honda City': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Toyota Vios': {
    'pickupAddress': 'Brgy. Anonas, Urdaneta City',
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
  },
  'Mitsubishi Montero Sport': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Toyota RAV4': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Nissan X-Trail': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
  'Toyota Fortuner': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Mazda CX-5': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Ford Everest': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'BMW M8': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'Ford Mustang': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Ferrari F8': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Mazda MX-5 Miata': {
    'pickupAddress': 'Brgy. Anonas, Urdaneta City',
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
  },
  'Nissan GT-R': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'Lamborghini Huracan': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'RAM 1500': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
  'Mitsubishi Strada (Triton)': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Ford Ranger': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Nissan Navara': {
    'pickupAddress': 'Brgy. Anonas, Urdaneta City',
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
  },
  'Chevrolet Colorado': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'Toyota Hilux': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
  'Hyundai Starex': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Nissan Urvan': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Kai Carnival': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Suzuki Ertiga': {
    'pickupAddress': 'Brgy. Anonas, Urdaneta City',
    'pickupLat': 15.9705,
    'pickupLng': 120.5685,
  },
  'Toyota HiAce': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
  'Maxus G10': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'Porsche Panamera': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Jaguar XJ': {
    'pickupAddress': 'McArthur Highway North, Urdaneta City',
    'pickupLat': 15.9920,
    'pickupLng': 120.5810,
  },
  'Lexus LS': {
    'pickupAddress': 'McArthur Highway, Urdaneta City',
    'pickupLat': 15.9761,
    'pickupLng': 120.5711,
  },
  'Bentley Continental GT': {
    'pickupAddress': 'Near Urdaneta Bus Terminal, Urdaneta City',
    'pickupLat': 15.9880,
    'pickupLng': 120.5780,
  },
  'Rolls-Royce Ghost': {
    'pickupAddress': 'Brgy. Nancamaliran East, Urdaneta City',
    'pickupLat': 15.9820,
    'pickupLng': 120.5740,
  },
  'Audi A8': {
    'pickupAddress': 'Brgy. San Vicente, Urdaneta City',
    'pickupLat': 15.9645,
    'pickupLng': 120.5655,
  },
};

class BookingDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> car;
  const BookingDetailsScreen({super.key, required this.car});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  int _currentStep = 0;

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();
  final _addressController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _pickupDate;
  DateTime? _returnDate;
  bool _isLoading = false;

  // Validation flags
  bool _isFullNameValid = false;
  bool _isEmailValid = false;
  bool _isContactValid = false;
  bool _isAddressValid = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _setCarLocation();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (doc.exists && mounted) {
      final data = doc.data()!;
      setState(() {
        _fullNameController.text = data['username'] ?? '';
        _emailController.text = data['email'] ?? '';
        _isFullNameValid = _fullNameController.text.isNotEmpty;
        _isEmailValid = _emailController.text.isNotEmpty;
      });
    }
  }

  void _setCarLocation() {
    final specs = _carSpecs[widget.car['name']];
    final pickupAddress = specs?['pickupAddress'] ?? 'Urdaneta City, Pangasinan';
    _locationController.text = pickupAddress;
  }

  void _validateFields() {
    setState(() {
      _isFullNameValid = _fullNameController.text.trim().isNotEmpty;
      _isEmailValid = _emailController.text.trim().isNotEmpty && 
                      _emailController.text.contains('@') && 
                      _emailController.text.contains('.');
      _isContactValid = _contactController.text.trim().isNotEmpty && 
                        _contactController.text.length >= 10;
      _isAddressValid = _addressController.text.trim().isNotEmpty;
    });
  }

  bool get _isFormValid {
    return _isFullNameValid && 
           _isEmailValid && 
           _isContactValid && 
           _isAddressValid &&
           _pickupDate != null && 
           _returnDate != null;
  }

  int get _rentalDays {
    if (_pickupDate == null || _returnDate == null) return 1;
    final diff = _returnDate!.difference(_pickupDate!).inDays;
    return diff <= 0 ? 1 : diff;
  }

  double get _totalPrice {
    final price = widget.car['price'] as String;
    final perDay = double.tryParse(price.replaceAll('/Day', '').replaceAll('\$', '').trim()) ?? 120;
    return perDay * _rentalDays;
  }

  String _formatDate(DateTime date) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showCalendar(bool isPickup) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _CalendarPicker(
        initialDate: isPickup ? (_pickupDate ?? DateTime.now()) : (_returnDate ?? DateTime.now().add(const Duration(days: 3))),
        minDate: isPickup ? DateTime.now() : (_pickupDate ?? DateTime.now()),
        isPickup: isPickup,
        onDateSelected: (date) {
          setState(() {
            if (isPickup) {
              _pickupDate = date;
              if (_returnDate != null && _returnDate!.isBefore(date)) {
                _returnDate = date.add(const Duration(days: 1));
              }
            } else {
              _returnDate = date;
            }
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _proceedToPayment() async {
    _validateFields();
    
    if (!_isFormValid) {
      String message = '';
      if (!_isFullNameValid) message = 'Please enter your full name';
      else if (!_isEmailValid) message = 'Please enter a valid email address';
      else if (!_isContactValid) message = 'Please enter a valid contact number (10+ digits)';
      else if (!_isAddressValid) message = 'Please enter your address';
      else if (_pickupDate == null) message = 'Please select a pickup date';
      else if (_returnDate == null) message = 'Please select a return date';
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final bookingRef = await FirebaseFirestore.instance.collection('bookings').add({
          'userId': user.uid,
          'carName': widget.car['name'],
          'carPrice': widget.car['price'],
          'carImage': widget.car['image'] ?? '',
          'fullName': _fullNameController.text.trim(),
          'email': _emailController.text.trim(),
          'contact': _contactController.text.trim(),
          'address': _addressController.text.trim(),
          'location': _locationController.text.trim(),
          'pickupDate': Timestamp.fromDate(_pickupDate!),
          'returnDate': Timestamp.fromDate(_returnDate!),
          'rentalDays': _rentalDays,
          'totalPrice': _totalPrice,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => PaymentMethodsScreen(
              car: widget.car,
              totalPrice: _totalPrice,
              pickupDate: _pickupDate,
              returnDate: _returnDate,
              bookingId: bookingRef.id,
            ),
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: ${e.toString()}', style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      bottomNavigationBar: _buildBottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildPersonalInfoFields(),
                    const SizedBox(height: 20),
                    _buildRentalDateSection(),
                    const SizedBox(height: 20),
                    _buildCarLocationSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 22),
            ),
          ),
          const Spacer(),
          Text('Booking Details', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = ['Booking details', 'Payment methods', 'Confirmation'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            children: List.generate(steps.length, (index) {
              final isCompleted = index < _currentStep;
              final isActive = index == _currentStep;
              return Expanded(
                child: Row(
                  children: [
                    if (index > 0) Expanded(child: Container(height: 2, color: isCompleted || isActive ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300))),
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: isCompleted || isActive ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300)),
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 14)
                          : Center(child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? Colors.white : (isDark ? Colors.white54 : Colors.grey.shade500)))),
                    ),
                    if (index < steps.length - 1) Expanded(child: Container(height: 2, color: isCompleted ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300))),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index == _currentStep;
              return Expanded(
                child: Text(steps[index],
                  style: GoogleFonts.poppins(fontSize: 9, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, color: isActive ? _primary : (isDark ? Colors.white54 : Colors.grey.shade400)),
                  textAlign: index == 0 ? TextAlign.left : index == steps.length - 1 ? TextAlign.right : TextAlign.center,
                  maxLines: 2,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoFields() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      children: [
        _buildTextField(
          controller: _fullNameController,
          hint: 'Full Name',
          icon: Icons.person_outline,
          onChanged: (_) => _validateFields(),
          isValid: _isFullNameValid,
          errorText: 'Full name is required',
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _emailController,
          hint: 'Email Address',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => _validateFields(),
          isValid: _isEmailValid,
          errorText: 'Enter a valid email address',
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _contactController,
          hint: 'Contact Number',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          onChanged: (_) => _validateFields(),
          isValid: _isContactValid,
          errorText: 'Enter a valid contact number (10+ digits)',
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _addressController,
          hint: 'Delivery Address',
          icon: Icons.home_outlined,
          onChanged: (_) => _validateFields(),
          isValid: _isAddressValid,
          errorText: 'Delivery address is required',
        ),
        const SizedBox(height: 4),
        Center(child: Text('...', style: GoogleFonts.poppins(fontSize: 18, color: isDark ? Colors.white54 : Colors.grey.shade400, letterSpacing: 4))),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
    bool isValid = true,
    String? errorText,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            cursorColor: _primary,
            style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
              prefixIcon: Icon(icon, color: isValid ? (isDark ? Colors.white54 : Colors.grey.shade400) : Colors.redAccent, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isValid ? (isDark ? Colors.grey.shade800 : Colors.grey.shade200) : Colors.redAccent),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isValid ? (isDark ? Colors.grey.shade800 : Colors.grey.shade200) : Colors.redAccent),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _primary),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        if (!isValid && errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              errorText,
              style: GoogleFonts.poppins(fontSize: 10, color: Colors.redAccent),
            ),
          ),
      ],
    );
  }

  Widget _buildRentalDateSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rental Date & Time', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildDateBox('Pick up Date', _pickupDate, true)),
            const SizedBox(width: 12),
            Expanded(child: _buildDateBox('Return Date', _returnDate, false)),
          ],
        ),
      ],
    );
  }

  Widget _buildDateBox(String label, DateTime? date, bool isPickup) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isError = (isPickup && _pickupDate == null) || (!isPickup && _returnDate == null);
    
    return GestureDetector(
      onTap: () => _showCalendar(isPickup),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isError ? Colors.redAccent : (isDark ? Colors.grey.shade800 : Colors.grey.shade200)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white54 : Colors.grey.shade400)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 14, color: _primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    date != null ? _formatDate(date) : 'Select date',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: date != null ? (isDark ? Colors.white : Colors.black87) : (isDark ? Colors.white54 : Colors.grey.shade400)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarLocationSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Pickup Location', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Fixed',
                style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: _primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
          ),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, color: _primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _locationController.text,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isValid = _isFormValid;
    
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Order summary (optional)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: _primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${_rentalDays} day${_rentalDays > 1 ? 's' : ''}',
                  style: GoogleFonts.poppins(fontSize: 12, color: _primary),
                ),
                Text(
                  '\$${_totalPrice.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: _primary),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading || !isValid ? null : _proceedToPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(
                      isValid ? '\$${_totalPrice.toStringAsFixed(0)} Pay Now' : 'Please fill all fields',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Custom Calendar Picker ─────────────────
class _CalendarPicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime minDate;
  final bool isPickup;
  final Function(DateTime) onDateSelected;
  const _CalendarPicker({required this.initialDate, required this.minDate, required this.isPickup, required this.onDateSelected});
  @override
  State<_CalendarPicker> createState() => _CalendarPickerState();
}

class _CalendarPickerState extends State<_CalendarPicker> {
  late DateTime _displayMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _displayMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
    _selectedDate = widget.initialDate;
  }

  void _prevMonth() => setState(() => _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1));
  void _nextMonth() => setState(() => _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1));
  bool _isDisabled(DateTime date) => date.isBefore(DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day));

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daysInMonth = DateUtils.getDaysInMonth(_displayMonth.year, _displayMonth.month);
    final firstWeekday = DateTime(_displayMonth.year, _displayMonth.month, 1).weekday % 7;
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(onTap: _prevMonth, child: Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? Colors.grey.shade800 : Colors.grey.shade100), child: Icon(Icons.chevron_left, size: 20, color: isDark ? Colors.white : Colors.black87))),
              Text('${months[_displayMonth.month - 1]} ${_displayMonth.year}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
              GestureDetector(onTap: _nextMonth, child: Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, color: isDark ? Colors.grey.shade800 : Colors.grey.shade100), child: Icon(Icons.chevron_right, size: 20, color: isDark ? Colors.white : Colors.black87))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdays.map((d) => SizedBox(width: 36, child: Text(d, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : Colors.grey.shade400), textAlign: TextAlign.center))).toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday) return const SizedBox();
              final day = index - firstWeekday + 1;
              final date = DateTime(_displayMonth.year, _displayMonth.month, day);
              final isSelected = _selectedDate != null && date.year == _selectedDate!.year && date.month == _selectedDate!.month && date.day == _selectedDate!.day;
              final disabled = _isDisabled(date);
              return GestureDetector(
                onTap: disabled ? null : () => setState(() => _selectedDate = date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: isSelected ? _primary : Colors.transparent),
                  child: Center(child: Text('$day', style: GoogleFonts.poppins(fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400, color: isSelected ? Colors.white : disabled ? (isDark ? Colors.white30 : Colors.grey.shade300) : (isDark ? Colors.white : Colors.black87)))),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(context), 
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), 
                  padding: const EdgeInsets.symmetric(vertical: 14)
                ), 
                child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87))
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: _selectedDate == null ? null : () => widget.onDateSelected(_selectedDate!), 
                style: ElevatedButton.styleFrom(backgroundColor: _primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14), elevation: 0), 
                child: Text('Done', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))
              )),
            ],
          ),
        ],
      ),
    );
  }
}