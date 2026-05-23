import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'confirmation.dart';

const Color _primary = Color(0xFF2B4C59);

class PaymentMethodsScreen extends StatefulWidget {
  final Map<String, dynamic> car;
  final double totalPrice;
  final DateTime? pickupDate;
  final DateTime? returnDate;
  final String? bookingId;
  
  const PaymentMethodsScreen({
    super.key, 
    required this.car, 
    required this.totalPrice, 
    this.pickupDate, 
    this.returnDate, 
    this.bookingId
  });

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _mmyyController = TextEditingController();
  final _cvcController = TextEditingController();
  
  bool _isLoading = false;
  bool _saveCard = false;
  String _selectedPaymentMethod = 'Credit Card';
  
  final List<String> _paymentMethods = ['Credit Card', 'GCash', 'PayMaya', 'Bank Transfer'];

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _cardNumberController.dispose();
    _mmyyController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  // Card Type Detection
  CardType _detectCardType(String number) {
    final cleanNumber = number.replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.isEmpty) return CardType.unknown;
    if (cleanNumber.startsWith('4')) return CardType.visa;
    if (RegExp(r'^5[1-5]').hasMatch(cleanNumber)) return CardType.mastercard;
    if (RegExp(r'^3[47]').hasMatch(cleanNumber)) return CardType.amex;
    if (cleanNumber.startsWith('6')) return CardType.discover;
    return CardType.unknown;
  }

  // Validation Methods
  bool _isValidCardNumber(String number) {
    final cleanNumber = number.replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.length != 16) return false;
    
    // Luhn algorithm
    int sum = 0;
    bool alternate = false;
    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cleanNumber[i]);
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  bool _isValidExpiry(String mmyy) {
    if (mmyy.length != 4) return false;
    int month = int.parse(mmyy.substring(0, 2));
    int year = int.parse(mmyy.substring(2, 4)) + 2000;
    DateTime now = DateTime.now();
    DateTime expiry = DateTime(year, month);
    return month >= 1 && month <= 12 && expiry.isAfter(now);
  }

  String _formatCardNumber(String number) {
    final cleanNumber = number.replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.isEmpty) return '●●●●  ●●●●  ●●●●  ●●●●';
    
    final buffer = StringBuffer();
    for (var i = 0; i < cleanNumber.length; i++) {
      if (i != 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(cleanNumber[i]);
    }
    // Add remaining placeholders
    while (buffer.length < 19) {
      if (buffer.length % 5 == 0 && buffer.length > 0) buffer.write('  ');
      buffer.write('●');
    }
    return buffer.toString();
  }

  Future<void> _saveCardForUser() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      
      final cardNumber = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
      if (cardNumber.length >= 4) {
        final last4 = cardNumber.substring(cardNumber.length - 4);
        
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('saved_cards')
            .add({
          'last4': last4,
          'cardType': _detectCardType(_cardNumberController.text).name,
          'expiry': _mmyyController.text,
          'cardHolderName': _fullNameController.text,
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // Just log the error, don't interrupt payment
      debugPrint('Error saving card: $e');
    }
  }

  Future<void> _processPayment() async {
    // Validate form
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));
      
      // Update booking in Firestore
      if (widget.bookingId != null) {
        final updateData = {
          'status': 'paid',
          'paidAt': FieldValue.serverTimestamp(),
          'paymentMethod': _selectedPaymentMethod,
          'totalAmount': widget.totalPrice,
        };
        
        // Add card info if credit card payment
        if (_selectedPaymentMethod == 'Credit Card') {
          final cleanCardNumber = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
          updateData['cardLast4'] = cleanCardNumber.length >= 4 
              ? cleanCardNumber.substring(cleanCardNumber.length - 4) 
              : '****';
          updateData['cardType'] = _detectCardType(_cardNumberController.text).name;
        }
        
        await FirebaseFirestore.instance
            .collection('bookings')
            .doc(widget.bookingId)
            .update(updateData);
        
        // Save card if requested
        if (_saveCard && _selectedPaymentMethod == 'Credit Card') {
          await _saveCardForUser();
        }
      }
      
      if (context.mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment successful!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
        
        // Navigate to confirmation
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ConfirmationScreen(
              car: widget.car,
              totalPrice: widget.totalPrice,
              pickupDate: widget.pickupDate,
              returnDate: widget.returnDate,
              bookingId: widget.bookingId,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildPriceSummary(),
                      const SizedBox(height: 16),
                      _buildPaymentTypeSelector(),
                      const SizedBox(height: 16),
                      if (_selectedPaymentMethod == 'Credit Card') ...[
                        _buildCreditCard(),
                        const SizedBox(height: 24),
                        _buildCardInformation(),
                        const SizedBox(height: 12),
                        _buildSaveCardOption(),
                      ] else ...[
                        _buildAlternativePaymentInfo(),
                      ],
                      const SizedBox(height: 24),
                      _buildPayNowButton(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Price Summary Widget ───────────────────
  Widget _buildPriceSummary() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tax = widget.totalPrice * 0.12;
    final total = widget.totalPrice + tax;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Rental Price', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
              Text('₱${widget.totalPrice.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tax (12% VAT)', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
              Text('₱${tax.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
              Text('₱${total.toStringAsFixed(2)}', 
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: _primary)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Top Bar ───────────────────────────────
  Widget _buildTopBar(BuildContext context) {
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
          Text('Payment Methods', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  // ─── Step Indicator ────────────────────────
  Widget _buildStepIndicator() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = ['Booking details', 'Payment methods', 'Confirmation'];
    const currentStep = 1;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            children: List.generate(steps.length, (index) {
              final isCompleted = index < currentStep;
              final isActive = index == currentStep;
              return Expanded(
                child: Row(
                  children: [
                    if (index > 0)
                      Expanded(child: Container(height: 2, color: isCompleted || isActive ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300))),
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: isCompleted || isActive ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300)),
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 14)
                          : Center(child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? Colors.white : (isDark ? Colors.white54 : Colors.grey.shade500)))),
                    ),
                    if (index < steps.length - 1)
                      Expanded(child: Container(height: 2, color: isCompleted ? _primary : (isDark ? Colors.grey.shade800 : Colors.grey.shade300))),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index == currentStep;
              return Expanded(
                child: Text(
                  steps[index],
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

  // ─── Payment Type Selector ─────────────────
  Widget _buildPaymentTypeSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedPaymentMethod,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: isDark ? Colors.white54 : Colors.grey.shade600),
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
          items: _paymentMethods.map((method) {
            return DropdownMenuItem(
              value: method,
              child: Row(
                children: [
                  _getPaymentIcon(method),
                  const SizedBox(width: 10),
                  Text(method),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
        ),
      ),
    );
  }

  Widget _getPaymentIcon(String method) {
    switch (method) {
      case 'Credit Card':
        return const Icon(Icons.credit_card, size: 20);
      case 'GCash':
        return Container(width: 20, height: 20, decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)));
      case 'PayMaya':
        return Container(width: 20, height: 20, decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)));
      default:
        return const Icon(Icons.account_balance, size: 20);
    }
  }

  // ─── Credit Card Display ───────────────────
  Widget _buildCreditCard() {
  final cardNumber = _cardNumberController.text;
  final expiryRaw = _mmyyController.text;
  final cardType = _detectCardType(cardNumber);
  
  // Safe function to display expiry - NO ERRORS GUARANTEED
  String _getDisplayExpiry() {
    try {
      if (expiryRaw.isEmpty) return 'MM/YY';
      
      // Get only digits
      final digits = expiryRaw.replaceAll(RegExp(r'\D'), '');
      
      if (digits.isEmpty) return 'MM/YY';
      
      // Safe formatting based on length
      if (digits.length == 1) {
        return digits;
      } else if (digits.length == 2) {
        return '${digits[0]}${digits[1]}/';
      } else if (digits.length >= 3) {
        final month = '${digits[0]}${digits[1]}';
        final year = digits.length >= 4 
            ? '${digits[2]}${digits[3]}' 
            : '${digits[2]}';
        return '$month/$year';
      }
    } catch (e) {
      // Fallback for any error
      return expiryRaw;
    }
    return 'MM/YY';
  }
  
  return AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    width: double.infinity,
    height: 200,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        colors: cardType.gradientColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          top: 20, left: 20,
          child: Icon(Icons.credit_card, color: Colors.white.withOpacity(0.8), size: 32),
        ),
        Positioned(
          top: 20, right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              cardType.name,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Positioned(
          bottom: 60, left: 20,
          child: Text(
            _formatCardNumber(cardNumber),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              letterSpacing: 2,
              fontWeight: FontWeight.w500,
              fontFamily: 'monospace',
            ),
          ),
        ),
        Positioned(
          bottom: 30, left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VALID THRU', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 8)),
              Text(
                _getDisplayExpiry(),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 30, right: 20,
          child: Text(
            _fullNameController.text.isEmpty ? 'CARD HOLDER' : _fullNameController.text.toUpperCase(),
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

  // ─── Card Information Form ─────────────────
  Widget _buildCardInformation() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Card information', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
        const SizedBox(height: 14),

        // Full Name
        TextFormField(
          controller: _fullNameController,
          cursorColor: _primary,
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
          validator: (value) => value == null || value.trim().isEmpty ? 'Please enter full name' : null,
          decoration: _inputDecoration('Full Name', isDark),
        ),
        const SizedBox(height: 12),

        // Email
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          cursorColor: _primary,
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter email';
            if (!value.contains('@')) return 'Enter valid email';
            return null;
          },
          decoration: _inputDecoration('Email Address', isDark),
        ),
        const SizedBox(height: 12),

        // Card Number
        TextFormField(
          controller: _cardNumberController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            CardNumberInputFormatter(),
          ],
          cursorColor: _primary,
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter card number';
            if (!_isValidCardNumber(value)) return 'Invalid card number';
            return null;
          },
          onChanged: (_) => setState(() {}),
          decoration: _inputDecoration('Card Number', isDark, suffix: _buildCardIcons(isDark)),
        ),
        const SizedBox(height: 12),

        // MM/YY + CVC
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _mmyyController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                  ExpiryDateFormatter(),
                ],
                cursorColor: _primary,
                style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (!_isValidExpiry(value.replaceAll('/', ''))) return 'Invalid date';
                  return null;
                },
                onChanged: (_) => setState(() {}),
                decoration: _inputDecoration('MM / YY', isDark),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _cvcController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                cursorColor: _primary,
                style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (value.length < 3) return 'Invalid';
                  return null;
                },
                decoration: _inputDecoration('CVC', isDark, suffix: Icon(Icons.help_outline, size: 16, color: isDark ? Colors.white54 : Colors.grey.shade400)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCardIcons(bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24, height: 16,
          decoration: BoxDecoration(color: const Color(0xFF1A1F71), borderRadius: BorderRadius.circular(3)),
          child: const Center(child: Text('VISA', style: TextStyle(fontSize: 6, fontWeight: FontWeight.bold, color: Colors.white))),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 24, height: 16,
          child: Stack(
            children: [
              Container(width: 16, height: 16, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEB001B))),
              Positioned(left: 8, child: Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF79E1B).withOpacity(0.85)))),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, bool isDark, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
      suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 12), child: suffix) : null,
      filled: true,
      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  // ─── Save Card Option ──────────────────────
  Widget _buildSaveCardOption() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Checkbox(
            value: _saveCard,
            onChanged: (val) => setState(() => _saveCard = val ?? false),
            activeColor: _primary,
            side: BorderSide(color: isDark ? Colors.white54 : Colors.grey.shade400),
          ),
          Text(
            'Save card for future payments',
            style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black54),
          ),
        ],
      ),
    );
  }

  // ─── Alternative Payment Info ──────────────
  Widget _buildAlternativePaymentInfo() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.qr_code_scanner, size: 48, color: _primary),
          const SizedBox(height: 12),
          Text(
            'You will be redirected to $_selectedPaymentMethod',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(
            'Click "Pay Now" to continue',
            style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ─── Pay Now Button ────────────────────────
  Widget _buildPayNowButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _processPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          elevation: 0,
          disabledBackgroundColor: _primary.withOpacity(0.5),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24, 
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text('Pay Now', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }
}

// ─── Custom Formatters ───────────────────────
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.length > 16) text = text.substring(0, 16);
    
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i != 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(text[i]);
    }
    
    return newValue.copyWith(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Remove non-digits
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    
    // Limit to 4 digits
    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }
    
    // Format with slash
    String formatted = '';
    if (digits.length >= 3) {
      String month = digits.substring(0, 2);
      String year = digits.substring(2);
      // Prevent invalid month > 12
      int monthNum = int.tryParse(month) ?? 0;
      if (monthNum > 12) {
        month = '12';
      } else if (monthNum == 0 && month.length == 2) {
        month = '01';
      }
      formatted = '$month/$year';
    } else if (digits.length == 2) {
      formatted = '$digits/';
    } else {
      formatted = digits;
    }
    
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ─── Card Type Extension ────────────────────
enum CardType { visa, mastercard, amex, discover, unknown }

extension CardTypeExt on CardType {
  String get name {
    switch (this) {
      case CardType.visa: return 'VISA';
      case CardType.mastercard: return 'MASTERCARD';
      case CardType.amex: return 'AMEX';
      case CardType.discover: return 'DISCOVER';
      default: return 'CARD';
    }
  }
  
  List<Color> get gradientColors {
    switch (this) {
      case CardType.visa: return [const Color(0xFF1A1F71), const Color(0xFF0A0E3E)];
      case CardType.mastercard: return [const Color(0xFFEB001B), const Color(0xFFF79E1B)];
      case CardType.amex: return [const Color(0xFF002663), const Color(0xFF006FCF)];
      case CardType.discover: return [const Color(0xFF4B4B4B), const Color(0xFF2D2D2D)];
      default: return [const Color(0xFF2B4C59), const Color(0xFF1A2F38)];
    }
  }
}