import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'Privacy Policy',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last updated: May 8, 2026',
              style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.grey.shade500),
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Information We Collect',
              content: 'We collect personal information such as your name, email address, phone number, and payment details when you create an account, make a booking, or contact our support team. We also collect usage data including your bookings, rental history, and reviews.',
            ),
            const SizedBox(height: 20),
            _buildSection(
              context,
              title: 'How We Use Your Information',
              content: 'Your information is used to process bookings, payments, and rental agreements; communicate with you about your bookings; provide customer support; and improve our services. We may also use your information to send promotional offers and updates with your consent.',
            ),
            const SizedBox(height: 20),
            _buildSection(
              context,
              title: 'Data Security',
              content: 'We implement appropriate security measures to protect your personal information from unauthorized access, alteration, disclosure, or destruction. All payment information is encrypted and processed through secure payment gateways.',
            ),
            const SizedBox(height: 20),
            _buildSection(
              context,
              title: 'Information Sharing',
              content: 'We do not sell, trade, or rent your personal information to third parties. We may share your information with car owners to facilitate rentals, with service providers who assist in our operations, or as required by law.',
            ),
            const SizedBox(height: 20),
            _buildSection(
              context,
              title: 'Your Rights',
              content: 'You have the right to access, update, or delete your personal information. You can also request a copy of your data or ask us to stop processing your information for marketing purposes.',
            ),
            const SizedBox(height: 20),
            _buildSection(
              context,
              title: 'Contact Us',
              content: 'If you have any questions about this Privacy Policy or our data practices, please contact us at: privacy@qent.com or through our Help Support page.',
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required String content}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade700, height: 1.5),
        ),
      ],
    );
  }
}