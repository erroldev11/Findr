import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'homescreen.dart';
import 'notification_service.dart';
import 'chat_service.dart';

const Color _primary = Color(0xFF2B4C59);

// Local car specs
final Map<String, Map<String, dynamic>> _carSpecs = {
  'Toyota Vios': {'owner': 'Sofia Lim', 'ownerColor': 0xFFB5651D},
  'Honda City': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Mitsubishi Montero Sport': {'owner': 'Carlos Mendoza', 'ownerColor': 0xFF2B4C59},
  'Ford Everest': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'BMW M8': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'Ford Mustang': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Nissan GT-R': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'Kai Forte (Cerato)': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'Nissan Almera': {'owner': 'Sofia Lim', 'ownerColor': 0xFFB5651D},
  'Mazda 3': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'Hyundai Accent': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
  'Toyota RAV4': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Nissan X-Trail': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
  'Toyota Fortuner': {'owner': 'Carlos Mendoza', 'ownerColor': 0xFF2B4C59},
  'Mazda CX-5': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'RAM 1500': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
  'Mitsubishi Strada (Triton)': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'Ford Ranger': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Nissan Navara': {'owner': 'Sofia Lim', 'ownerColor': 0xFFB5651D},
  'Chevrolet Colorado': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'Toyota Hilux': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
  'Hyundai Starex': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'Nissan Urvan': {'owner': 'Carlos Mendoza', 'ownerColor': 0xFF2B4C59},
  'Kai Carnival': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Suzuki Ertiga': {'owner': 'Sofia Lim', 'ownerColor': 0xFFB5651D},
  'Toyota HiAce': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
  'Maxus G10': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'Porsche Panamera': {'owner': 'Carlos Mendoza', 'ownerColor': 0xFF2B4C59},
  'Jaguar XJ': {'owner': 'Luis Garcia', 'ownerColor': 0xFFC0392B},
  'Lexus LS': {'owner': 'Marco Reyes', 'ownerColor': 0xFF5C8A6E},
  'Bentley Continental GT': {'owner': 'Carlos Mendoza', 'ownerColor': 0xFF2B4C59},
  'Rolls-Royce Ghost': {'owner': 'James Santos', 'ownerColor': 0xFF2B6CB0},
  'Audi A8': {'owner': 'Dana Cruz', 'ownerColor': 0xFF7B5EA7},
};

class PaymentSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> car;
  final double totalPrice;
  final DateTime? pickupDate;
  final DateTime? returnDate;
  final String? bookingId;
  final String fullName;
  final String paymentMethod;

  const PaymentSuccessScreen({
    super.key,
    required this.car,
    required this.totalPrice,
    this.pickupDate,
    this.returnDate,
    this.bookingId,
    required this.fullName,
    required this.paymentMethod,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year.toString().substring(2)}';
  }

  String _formatTransactionDate() {
    final now = DateTime.now();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year.toString().substring(2)} - $hour:$min';
  }

  Widget _getPaymentMethodIcon(String method) {
    switch (method.toLowerCase()) {
      case 'credit card':
        return const Icon(Icons.credit_card, size: 20, color: _primary);
      case 'gcash':
        return Container(
          width: 20, height: 20,
          decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)),
          child: const Center(child: Text('G', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
        );
      case 'paymaya':
        return Container(
          width: 20, height: 20,
          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
          child: const Center(child: Text('P', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
        );
      case 'bank transfer':
        return const Icon(Icons.account_balance, size: 20, color: _primary);
      default:
        return const Icon(Icons.payment, size: 20, color: _primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildSuccessBadge(),
                    const SizedBox(height: 24),
                    _buildBookingInfo(context),
                    const SizedBox(height: 20),
                    _buildTransactionDetail(context),
                    const SizedBox(height: 30),
                    _buildBackToHomeButton(context),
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
          Text('Payment Status', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          const SizedBox(width: 36),
        ],
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 110, height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green.withOpacity(0.1),
                ),
              ),
              CustomPaint(
                size: const Size(90, 90),
                painter: _SpikeBadgePainter(),
              ),
              const Icon(Icons.check, color: Colors.white, size: 40),
            ],
          ),
          const SizedBox(height: 16),
          Text('Payment Successful', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black)),
          const SizedBox(height: 4),
          Text('Your car rent booking has been successfully confirmed', 
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.black45), 
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingInfo(BuildContext context) {
    final rentalDate = (pickupDate != null && returnDate != null)
        ? '${_formatDate(pickupDate)} - ${_formatDate(returnDate)}'
        : '—';
    
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking Information', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),
          _buildInfoRow(context, 'Car Model', car['name']),
          _buildInfoRow(context, 'Rental Date', rentalDate),
          _buildInfoRow(context, 'Name', fullName),
          _buildInfoRow(context, 'Booking ID', bookingId ?? '—'),
          _buildInfoRowWithIcon(context, 'Payment Method', paymentMethod),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithIcon(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
          Row(
            children: [
              Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(width: 8),
              _getPaymentMethodIcon(value),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetail(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Transaction Detail', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 12),
          _buildTxRow(context, 'Transaction Date', _formatTransactionDate()),
          const SizedBox(height: 8),
          Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, thickness: 1),
          const SizedBox(height: 12),
          _buildTotalRow(context, 'Total Amount', '\$${totalPrice.toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _buildTxRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
        Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: _primary)),
      ],
    );
  }

  Widget _buildBackToHomeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () async {
          await NotificationService.addNotification(
            icon: 'verified',
            title: 'Car Booking Successful',
            message: 'Your car is ready! Check your email for the booking and pickup instructions. Safe travels!',
          );
          await NotificationService.addNotification(
            icon: 'receipt',
            title: 'Payment Confirmed',
            message: 'You have successfully made your payment of \$${totalPrice.toStringAsFixed(2)}.',
          );
          
          final specs = _carSpecs[car['name']];
          final ownerName = specs?['owner'] ?? 'Car Owner';
          
          await ChatService.addChat(
            ownerName: ownerName,
            ownerColor: specs?['ownerColor']?.toString() ?? '0xFF2B4C59',
            carName: car['name'],
            carImage: car['image'] ?? '',
          );
          
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          elevation: 0,
        ),
        child: Text('Back to Home', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }
}

// Custom Painter para sa badge
class _SpikeBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.green..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.75;
    const spikes = 12;
    final path = Path();

    for (int i = 0; i < spikes * 2; i++) {
      final angle = (i * 3.14159265 / spikes) - 3.14159265 / 2;
      final radius = i.isEven ? outerRadius : innerRadius;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}