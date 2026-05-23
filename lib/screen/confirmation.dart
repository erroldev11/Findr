import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_success.dart';

const Color _primary = Color(0xFF2B4C59);
const double _serviceFee = 15.0;
const double _taxRate = 0.12; // 12% VAT

class ConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> car;
  final double totalPrice;
  final DateTime? pickupDate;
  final DateTime? returnDate;
  final String? bookingId;

  const ConfirmationScreen({
    super.key,
    required this.car,
    required this.totalPrice,
    this.pickupDate,
    this.returnDate,
    this.bookingId,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  Map<String, dynamic>? _bookingData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchBookingData();
  }

  Future<void> _fetchBookingData() async {
    if (widget.bookingId == null) {
      setState(() {
        _isLoading = false;
        _error = 'No booking ID available';
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('bookings')
          .doc(widget.bookingId)
          .get();

      if (doc.exists && mounted) {
        setState(() {
          _bookingData = doc.data();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'Booking not found';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Error loading booking: ${e.toString()}';
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDateFromTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '—';
    return _formatDate(timestamp.toDate());
  }

  // Compute total with tax and service fee
  double get _rentalPrice => widget.totalPrice;
  double get _taxAmount => widget.totalPrice * _taxRate;
  double get _grandTotal => widget.totalPrice + _taxAmount + _serviceFee;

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
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: _primary,
                      ),
                    )
                  : _error != null
                      ? _buildErrorWidget()
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              _buildCarImage(),
                              const SizedBox(height: 12),
                              _buildCarNameRating(),
                              const SizedBox(height: 16),
                              _buildDivider(),
                              _buildBookingInfo(),
                              _buildDivider(),
                              _buildPaymentInfo(),
                              const SizedBox(height: 24),
                              _buildConfirmButton(context),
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

  Widget _buildErrorWidget() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
          const SizedBox(height: 12),
          Text(
            _error!,
            style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white70 : Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _isLoading = true;
                _error = null;
                _fetchBookingData();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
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
          Text('Confirmation', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = ['Booking details', 'Payment methods', 'Confirmation'];
    const currentStep = 2;
    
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

  Widget _buildCarImage() {
    final hasImage = widget.car['image'] != null && widget.car['image'] != '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(widget.car['image'], fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 60),
              ),
            )
          : Icon(Icons.directions_car, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 60),
    );
  }

  Widget _buildCarNameRating() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.car['name'], style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Text('${widget.car['rating']}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
                const SizedBox(width: 4),
                const Icon(Icons.star, color: Colors.amber, size: 16),
              ],
            ),
            Text('(100+ Reviews)', style: GoogleFonts.poppins(fontSize: 9, color: isDark ? Colors.white54 : Colors.black45)),
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, thickness: 1, height: 24);
  }

  Widget _buildBookingInfo() {
    final data = _bookingData;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Booking Information', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        const SizedBox(height: 12),
        _buildInfoRow('Booking ID', widget.bookingId ?? '—'),
        _buildInfoRow('Name', data?['fullName'] ?? '—'),
        _buildInfoRow('Pick up Date', _formatDateFromTimestamp(data?['pickupDate'])),
        _buildInfoRow('Return Date', _formatDateFromTimestamp(data?['returnDate'])),
        _buildInfoRow('Location', data?['location'] ?? '—'),
        _buildInfoRow('Contact', data?['contact'] ?? '—'),
        _buildInfoRow('Payment Method', data?['paymentMethod'] ?? 'Credit Card'),
        _buildInfoRow('Status', data?['status'] ?? 'pending',
            statusColor: _getStatusColor(data?['status'])),
      ],
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.black87;
    }
  }

  Widget _buildInfoRow(String label, String value, {Color? statusColor}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text('• ', style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54)),
              Text(label, style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54)),
            ],
          ),
          Text(value, 
            style: GoogleFonts.poppins(
              fontSize: 12, 
              fontWeight: FontWeight.w500, 
              color: statusColor ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Details', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        const SizedBox(height: 12),
        _buildPaymentRow('Rental Price', '\$${_rentalPrice.toStringAsFixed(2)}'),
        _buildPaymentRow('Tax (12% VAT)', '\$${_taxAmount.toStringAsFixed(2)}'),
        _buildPaymentRow('Service Fee', '\$${_serviceFee.toStringAsFixed(2)}'),
        const SizedBox(height: 8),
        Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, thickness: 1),
        const SizedBox(height: 8),
        _buildPaymentRow('Total Amount', '\$${_grandTotal.toStringAsFixed(2)}', isBold: true, isTotal: true),
      ],
    );
  }

  Widget _buildPaymentRow(String label, String value, {bool isBold = false, bool isTotal = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label, 
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 14 : 12, 
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400, 
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          Text(
            value, 
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16 : 12, 
              fontWeight: isBold || isTotal ? FontWeight.w700 : FontWeight.w500, 
              color: isTotal ? _primary : (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          // Update booking status to completed
          if (widget.bookingId != null) {
            FirebaseFirestore.instance
                .collection('bookings')
                .doc(widget.bookingId)
                .update({
              'confirmedAt': FieldValue.serverTimestamp(),
              'status': 'completed',
            }).catchError((e) {
              print('Error updating booking: $e');
            });
          }
          
          // Pass all data to PaymentSuccessScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => PaymentSuccessScreen(
                car: widget.car,
                totalPrice: _grandTotal,
                pickupDate: widget.pickupDate,
                returnDate: widget.returnDate,
                bookingId: widget.bookingId,
                fullName: _bookingData?['fullName'] ?? '—',
                paymentMethod: _bookingData?['paymentMethod'] ?? 'Credit Card',
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Text('Confirm Booking', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }
}