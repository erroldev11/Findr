import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_service.dart';

const Color _primary = Color(0xFF2B4C59);

// Enhanced chatbot with more natural responses (same as before, no changes needed)
String _getBotReply(String message) {
  final msg = message.toLowerCase().trim();
  final now = DateTime.now();
  
  // Time-based greetings
  if (now.hour < 12) {
    if (msg.contains('good morning') || msg == 'morning') {
      return 'Good morning! ☀️ Hope you\'re having a great start to your day! Ready to hit the road? 🚗';
    }
  } else if (now.hour < 18) {
    if (msg.contains('good afternoon') || msg == 'afternoon') {
      return 'Good afternoon! 🌤️ How\'s your day going so far? Need anything for your rental?';
    }
  } else {
    if (msg.contains('good evening') || msg == 'evening') {
      return 'Good evening! 🌙 Hope you had a wonderful day! I\'m here if you need any assistance.';
    }
  }

  // Greetings
  if (msg.contains('hello') || msg.contains('hi') || msg.contains('hey')) {
    final greetings = [
      'Hello there! 👋 Great to hear from you! How can I make your rental experience awesome today?',
      'Hey! 👋 Ready for your next adventure? I\'m here to help!',
      'Hi! 👋 Welcome back! What can I do for you today?',
      'Hello! 👋 I\'m your Findr assistant. How can I help you with your car rental?',
      'Hey hey! 👋 Excited to assist you today! What do you need?',
    ];
    return greetings[now.millisecondsSinceEpoch % greetings.length];
  }

  // How are you
  if (msg.contains('how are you') || msg.contains('kamusta') || msg.contains('how\'s it going') || msg.contains('what\'s up')) {
    final howAreYou = [
      'I\'m doing fantastic, thanks for asking! 😊 Really excited to help you with your car rental today! How about you?',
      'Doing great! 💪 Just here waiting to assist you with anything you need. How can I make your day better?',
      'I\'m awesome! 🌟 Thanks for checking in! Ready to help you find the perfect ride or answer any questions!',
      'Couldn\'t be better! ☕️ Just finished my morning coffee and I\'m fully charged to help you! What\'s on your mind?',
    ];
    return howAreYou[now.millisecondsSinceEpoch % howAreYou.length];
  }

  // Thanks
  if (msg.contains('thank') || msg.contains('salamat') || msg.contains('thanks') || msg.contains('appreciate')) {
    final thanks = [
      'You\'re absolutely welcome! 😊 It\'s my pleasure to help you. Is there anything else I can assist you with?',
      'Happy to help! 🙌 That\'s what I\'m here for! Don\'t hesitate to reach out if you need anything else.',
      'My pleasure! 🎉 I\'m glad I could help! Safe travels and enjoy your ride!',
      'You\'re welcome! 💙 If you ever need anything else, I\'m just a message away!',
      'Anytime! 😊 That\'s why I\'m here - to make your car rental experience smooth and enjoyable!',
    ];
    return thanks[now.millisecondsSinceEpoch % thanks.length];
  }

  // Okay / Noted
  if (msg.contains('okay') || msg.contains('ok') || msg.contains('noted') || msg.contains('sige') || msg.contains('sure') || msg.contains('got it')) {
    final okReplies = [
      'Perfect! 🙌 I\'ve noted that down. Let me know if you need anything else!',
      'Awesome! 👍 Everything is set on my end. Ready when you are!',
      'Great! 🎯 I\'ll make sure everything is prepared for your rental. Anything else you need?',
      'Sounds good! ✅ Just let me know if anything changes or if you have questions!',
      'Got it! 📝 I\'ll take care of that for you. Is there anything else I can help with?',
    ];
    return okReplies[now.millisecondsSinceEpoch % okReplies.length];
  }

  // Pickup / Location
  if (msg.contains('pick up') || msg.contains('pickup') || msg.contains('location') || msg.contains('where') || msg.contains('address') || msg.contains('meet')) {
    final locationReplies = [
      '📍 Your car will be waiting for you at the pickup location you selected during booking. The exact address is in your booking confirmation email. Need me to help you find it?',
      '🚗 For pickup details, please check the "Booking Details" section in your app. You\'ll find the complete address and instructions there! Would you like me to walk you through it?',
      '🏢 Your designated pickup point is listed in your booking confirmation. It\'s where the car owner will meet you. Let me know if you need directions!',
      '📍 I can help with that! The pickup location is specified in your booking details. Do you need assistance navigating there?',
    ];
    return locationReplies[now.millisecondsSinceEpoch % locationReplies.length];
  }

  // Time / Schedule
  if (msg.contains('when') || msg.contains('time') || msg.contains('kailan') || msg.contains('schedule') || msg.contains('pickup time')) {
    final timeReplies = [
      '⏰ Your car will be ready exactly at your selected pickup time! Please arrive a few minutes early to complete the handover smoothly. Need to adjust your schedule?',
      '🕐 The pickup time you selected during booking is confirmed! You\'ll receive a reminder 1 hour before. Would you like me to check your booking time for you?',
      '📅 Your scheduled pickup is in your booking details. Make sure to be on time so you don\'t miss out on your adventure! Need to reschedule?',
      '⌚️ Your car will be available at the time you chose. The car owner will be waiting for you. Let me know if you need to modify the time!',
    ];
    return timeReplies[now.millisecondsSinceEpoch % timeReplies.length];
  }

  // Car condition
  if (msg.contains('condition') || msg.contains('clean') || msg.contains('fuel') || msg.contains('gas') || msg.contains('maintenance') || msg.contains('ready')) {
    final carReplies = [
      '🚗✨ Your car is in pristine condition! It\'s been fully detailed, sanitized, and inspected. The fuel tank is full and it\'s ready to hit the road! Any specific concerns?',
      '🔧 I can assure you that the car has passed our 50-point safety inspection. Everything from brakes to tires has been checked. You\'re getting a top-notch vehicle!',
      '⛽️ The car comes with a full tank of gas! Just bring it back with the same level to avoid extra charges. Need to know where the nearest gas station is?',
      '🧼 The car has been professionally cleaned and disinfected inside and out. It smells great and looks amazing! You\'ll love it! Ready for your adventure?',
      '🛞 All maintenance is up to date - oil change, tire pressure, brakes, everything! The car is in excellent mechanical condition. Drive with confidence!',
    ];
    return carReplies[now.millisecondsSinceEpoch % carReplies.length];
  }

  // Cancel / Refund
  if (msg.contains('cancel') || msg.contains('refund') || msg.contains('change my mind') || msg.contains('i dont want')) {
    final cancelReplies = [
      '😟 I\'m sorry to hear you\'re considering cancellation. Please note that cancellations made less than 24 hours before pickup may incur a fee. Would you like me to explain our cancellation policy in detail?',
      '📋 Let me help you with that. You can cancel your booking through the "My Bookings" section. Refunds are processed within 5-7 business days. Is there anything I can do to help you keep your booking?',
      '💔 I understand plans change! For cancellations, please contact our support team directly at support@findr.com. They\'ll process your request as quickly as possible.',
      '🔄 If you\'re cancelling because of a scheduling conflict, we might be able to adjust your dates instead! Would rescheduling work better for you?',
    ];
    return cancelReplies[now.millisecondsSinceEpoch % cancelReplies.length];
  }

  // Price / Payment
  if (msg.contains('price') || msg.contains('pay') || msg.contains('payment') || msg.contains('cost') || msg.contains('magkano') || msg.contains('how much') || msg.contains('total')) {
    final priceReplies = [
      '💰 Your payment has been successfully processed! The total amount includes the daily rental rate, service fee, and applicable taxes. You can view the complete breakdown in your booking confirmation email.',
      '💳 Payment confirmed! The charge will appear as "Findr" on your statement. Have you received your receipt? I can resend it if needed!',
      '🤑 Great question! Your total includes the car rental, insurance coverage, and our 24/7 support service. Everything is covered so you can drive worry-free!',
      '💸 Your payment is complete and secure. No hidden fees! Everything was clearly outlined during checkout. Need me to email you another receipt?',
    ];
    return priceReplies[now.millisecondsSinceEpoch % priceReplies.length];
  }

  // Help
  if (msg.contains('help') || msg.contains('tulong') || msg.contains('assist') || msg.contains('support') || msg.contains('can you')) {
    final helpReplies = [
      '🤝 Of course! I\'m here to help with anything you need. You can ask me about: \n• Your booking details 🚗\n• Pickup and return instructions 📍\n• Payment and receipts 💳\n• Cancellation policy 📋\n• Car condition and features ✨\n\nWhat would you like help with?',
      '🎯 Absolutely! I\'d love to assist you. Just let me know what you need - I can help with booking questions, car details, payment issues, or anything else!',
      '🙋‍♀️ I\'m here for you! Need help finding something specific? You can also check our FAQ section or contact our 24/7 support team at (02) 8888-8888.',
      '💡 Need assistance? I can guide you through the rental process, help you understand your booking, or connect you with a live agent. What do you need?',
    ];
    return helpReplies[now.millisecondsSinceEpoch % helpReplies.length];
  }

  // Return
  if (msg.contains('return') || msg.contains('drop off') || msg.contains('give back') || msg.contains('ibalik')) {
    final returnReplies = [
      '🔄 For car return, please bring the vehicle back to the same pickup location at your scheduled return time. Make sure it has the same fuel level as when you picked it up!',
      '📍 Return your car to the original pickup point. The car owner will meet you there for inspection. Please don\'t forget to remove all personal belongings!',
      '📅 Your return date and time are in your booking details. Late returns may incur additional charges, so please be on time! Need to extend your rental?',
      '✅ When returning, the owner will check the car for any damage and fuel level. Everything looks good? Then you\'re all done! Thanks for renting with Findr!',
    ];
    return returnReplies[now.millisecondsSinceEpoch % returnReplies.length];
  }

  // Extend
  if (msg.contains('extend') || msg.contains('add days') || msg.contains('longer') || msg.contains('extra day')) {
    final extendReplies = [
      '📆 Want to extend your rental? That\'s awesome! Please contact our support team as soon as possible to check availability and pricing. We\'ll do our best to accommodate you!',
      '➕ Extending your trip? Great news! You can request an extension through the app or by messaging us directly. Additional charges will apply based on current rates.',
      '⏰ Need more time with the car? I can help arrange an extension! Just let me know how many extra days you need and we\'ll check if the car is available.',
      '✨ Of course you can extend! Please reach out to support at least 24 hours before your return time so we can adjust your booking smoothly!',
    ];
    return extendReplies[now.millisecondsSinceEpoch % extendReplies.length];
  }

  // Documents
  if (msg.contains('license') || msg.contains('driver') || msg.contains('id') || msg.contains('requirements') || msg.contains('need to bring')) {
    final docReplies = [
      '📄 Please bring your valid driver\'s license and a government-issued ID for verification. The car owner will check these before handing over the keys!',
      '🪪 You\'ll need your physical driver\'s license and the same ID you used for booking. Make sure they\'re valid and not expired!',
      '✅ Requirements: Valid driver\'s license (at least 1 year old), government ID, and your booking confirmation (digital is fine!). Everything ready?',
      '📋 Don\'t forget to bring your driver\'s license and a copy of your booking confirmation! The car owner will also do a quick verification. Super easy!',
    ];
    return docReplies[now.millisecondsSinceEpoch % docReplies.length];
  }

  // Deposit
  if (msg.contains('deposit') || msg.contains('hold') || msg.contains('security deposit')) {
    final depositReplies = [
      '💰 A security deposit hold will be placed on your card. Don\'t worry - it\'s released within 7 days after return as long as there\'s no damage or violation.',
      '💳 The deposit hold amount varies by car. It will be released automatically after successful return. You can see the exact amount in your booking details!',
      '🔒 The deposit is a temporary hold, not a charge! It protects both you and the owner. It\'ll be released within 5-7 business days after return.',
      '💵 Yes, a refundable security deposit is required. It covers potential damages or traffic violations. Get the car back in good condition and you\'ll get it back!',
    ];
    return depositReplies[now.millisecondsSinceEpoch % depositReplies.length];
  }

  // Compliment
  if (msg.contains('good service') || msg.contains('great') || msg.contains('awesome') || msg.contains('amazing') || msg.contains('love it')) {
    final complimentReplies = [
      '🥹 Thank you so much! Reading this made my day! We always strive to give our users the best experience possible. You\'re awesome! 🌟',
      '🎉 I\'m so happy to hear that! This is exactly why we do what we do. Thank you for choosing Findr! Drive safe and enjoy every moment! 🚗💨',
      '💙 You\'re too kind! We truly appreciate your support. If you have a moment, please leave us a review - it really helps others discover Findr!',
      '🙌 Wow, thank you! Our team works hard to make car rental easy and enjoyable. Comments like this keep us motivated! Have an amazing trip!',
    ];
    return complimentReplies[now.millisecondsSinceEpoch % complimentReplies.length];
  }

  // Problem
  if (msg.contains('problem') || msg.contains('issue') || msg.contains('not working') || msg.contains('error')) {
    final problemReplies = [
      '😟 I\'m sorry you\'re experiencing an issue. Can you tell me more about what\'s happening? Our support team is also available 24/7 at (02) 8888-8888.',
      '🔧 Let me help you troubleshoot! Please describe the problem in detail. If I can\'t fix it, I\'ll connect you with a live agent immediately.',
      '🤔 I understand technical issues can be frustrating. What specific problem are you encountering? I\'m here to help resolve it as quickly as possible!',
      '📞 For urgent issues, please call our hotline at (02) 8888-8888. Otherwise, describe your problem and I\'ll do my best to find a solution for you!',
    ];
    return problemReplies[now.millisecondsSinceEpoch % problemReplies.length];
  }

  // Weather
  if (msg.contains('weather') || msg.contains('rain') || msg.contains('sunny')) {
    final weatherReplies = [
      '🌤️ I hope the weather is perfect for your drive! Check your local forecast before heading out - safety first!',
      '☔️ If it\'s raining, don\'t worry - our cars come with excellent wipers and tires. Drive carefully and enjoy the cozy vibes! 🚗💨',
      '☀️ Perfect day for a drive! Just keep sunscreen and water with you. The car has great AC to keep you cool!',
      '❄️ Cold outside? The car\'s heater works great! Let me know if you need tips for driving in cold weather.',
    ];
    return weatherReplies[now.millisecondsSinceEpoch % weatherReplies.length];
  }

  // Food
  if (msg.contains('food') || msg.contains('restaurant') || msg.contains('eat') || msg.contains('recommend')) {
    final foodReplies = [
      '🍕 Great question! While I don\'t know your exact area, Google Maps is your best friend. You can search for highly-rated restaurants near you!',
      '🍜 The area around your pickup location has some amazing local spots! Check Google reviews - anything 4.5 stars and above is usually fantastic!',
      '☕️ Need coffee? Most pickup locations have nearby cafes. I recommend using Google Maps - just search "coffee near me" and you\'ll find great options!',
      '🍔 I wish I could recommend specific places, but it depends on your location. The gas stations near pickup points often have convenience stores with snacks!',
    ];
    return foodReplies[now.millisecondsSinceEpoch % foodReplies.length];
  }

  // Navigation
  if (msg.contains('gps') || msg.contains('navigation') || msg.contains('waze') || msg.contains('google maps')) {
    final navReplies = [
      '🗺️ The car has a phone mount for easy GPS viewing. I recommend using Waze or Google Maps for real-time traffic updates!',
      '📍 Most cars come with Apple CarPlay / Android Auto! Just plug in your phone and your GPS will show on the big screen. So convenient!',
      '🧭 For navigation, you can use your phone with the provided car mount. Waze is great for avoiding traffic, while Google Maps is excellent for accuracy.',
      '🚦 Need directions? Use your favorite GPS app. Just be careful to mount your phone safely or have a passenger navigate for you!',
    ];
    return navReplies[now.millisecondsSinceEpoch % navReplies.length];
  }

  // Gas station
  if (msg.contains('gas station') || msg.contains('petrol') || msg.contains('refuel')) {
    final fuelReplies = [
      '⛽️ Gas stations are usually within 5 minutes of most pickup locations. Just search "gas station" on Google Maps! Remember to return with a full tank!',
      '🛢️ Need to refuel before returning? Most gas stations near the pickup point will work. Keep your receipt just in case!',
      '📍 The pickup location has several gas stations nearby within 1-2km. You\'ll pass them on your way to drop off!',
      '⛽️ Pro tip: Use GasBuddy or Waze to find the cheapest gas prices near you. Save money while filling up!',
    ];
    return fuelReplies[now.millisecondsSinceEpoch % fuelReplies.length];
  }

  // Emergency
  if (msg.contains('accident') || msg.contains('emergency') || msg.contains('crash') || msg.contains('towing')) {
    final emergencyReplies = [
      '🚨 I\'m really sorry to hear that. First, make sure everyone is safe. Call emergency services immediately if needed (911). Then contact our 24/7 support at (02) 8888-8888.',
      '⚠️ Safety is the priority! Please ensure everyone is okay. Call for help if needed. Our support team is ready to assist you with insurance and towing.',
      '😟 I understand this is stressful. Take a deep breath. Call emergency services first if needed. Then contact us - we\'ll help guide you through the next steps.',
      '🆘 Emergency? Call 911. For non-emergency accidents, please call our support hotline. We have insurance coverage to help you in these situations.',
    ];
    return emergencyReplies[now.millisecondsSinceEpoch % emergencyReplies.length];
  }

  // Music
  if (msg.contains('music') || msg.contains('bluetooth') || msg.contains('radio') || msg.contains('speaker')) {
    final musicReplies = [
      '🎵 Most of our cars have Bluetooth! Just pair your phone and play your favorite playlist. Road trips are better with good music! 🎸',
      '📱 The car has AUX and USB connections too! YouTube Music, Spotify, Apple Music - whatever you prefer! What\'s on your playlist?',
      '🔊 The sound system in this car is pretty good! Just connect via Bluetooth or use the built-in radio. Enjoy the ride with your favorite tunes!',
      '🎧 Pro tip: Create an offline playlist before your trip in case signal is spotty. Then you can sing along the whole way! 🎤',
    ];
    return musicReplies[now.millisecondsSinceEpoch % musicReplies.length];
  }

  // Parking
  if (msg.contains('parking') || msg.contains('park')) {
    final parkingReplies = [
      '🅿️ The pickup location has designated parking areas. For your destination, apps like ParkMobile can help you find and pay for parking easily!',
      '🚗 Easy parking is available at the pickup point. For other locations, check local parking apps - they\'ll show you nearby garages and rates.',
      '📍 Most areas have street parking or garages nearby. Just check the signs for time limits and payment requirements. Need help finding a spot?',
      '🅿️ I recommend downloading a parking app like ParkMobile or SpotHero - they make finding and paying for parking super convenient!',
    ];
    return parkingReplies[now.millisecondsSinceEpoch % parkingReplies.length];
  }

  // Default replies
  final defaultReplies = [
    '😊 Thanks for messaging! I want to make sure you have the best rental experience. Can you tell me more about what you need? I\'m here to help!',
    '🚗 I\'m not sure I fully understand. Could you give me more details? Whether it\'s about booking, pickup, or something else - just let me know!',
    '💬 Got it! Let me think about that for a moment. While I do, is there anything specific about your rental you\'d like me to check for you?',
    '🌟 I appreciate you reaching out! To give you the most helpful answer, could you tell me a bit more about what you\'re looking for?',
    '📱 You can also check our FAQ section in the app or website! But I\'d love to help you directly - just tell me what you need and I\'ll do my best!',
    '🎯 I hear you! Let me help with that. Would you like me to connect you with our support team? They can handle more complex questions instantly!',
    '💪 Whatever you need, I\'ve got your back! Just let me know the details and I\'ll find the best solution for you. That\'s what I\'m here for!',
    '😄 Life is better on the road, right? Let me know how I can make your rental experience even better!',
  ];
  
  return defaultReplies[now.millisecondsSinceEpoch % defaultReplies.length];
}

class ChatScreen extends StatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  Map<String, dynamic>? _chatData;

  @override
  void initState() {
    super.initState();
    _loadChatData();
  }

  Future<void> _loadChatData() async {
    final doc = await ChatService.getChatsStream().first.then((list) {
      try {
        return list.firstWhere((d) => d.id == widget.chatId);
      } catch (e) {
        return null;
      }
    });
    
    if (doc != null && mounted) {
      setState(() {
        _chatData = doc.data() as Map<String, dynamic>;
      });
    }
  }

  void _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    await ChatService.sendMessage(widget.chatId, text);
    _msgController.clear();
    _scrollToBottom();

    Future.delayed(const Duration(seconds: 1), () {
      final reply = _getBotReply(text);
      ChatService.addBotReply(widget.chatId, reply);
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: StreamBuilder<List<QueryDocumentSnapshot>>(
                stream: ChatService.getMessagesStream(widget.chatId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primary),
                    );
                  }

                  final messages = snapshot.data ?? [];
                  
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final data = messages[index].data() as Map<String, dynamic>;
                      return _buildMessage(
                        data['text'] ?? '',
                        data['isMe'] ?? false,
                        data['timestamp'],
                      );
                    },
                  );
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final ownerName = _chatData?['ownerName'] ?? 'Car Owner';
    final carName = _chatData?['carName'] ?? '';
    final carImage = _chatData?['carImage'] ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)],
              ),
              child: Icon(Icons.chevron_left, color: isDark ? Colors.white : Colors.black87, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _primary.withOpacity(0.15)),
            child: ClipOval(
              child: carImage != ''
                  ? Image.asset(carImage, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(child: Text(ownerName[0], style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: _primary))))
                  : Center(child: Text(ownerName[0], style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: _primary))),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ownerName, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
              Text(carName, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white54 : Colors.black45)),
            ],
          ),
          const Spacer(),
          Icon(Icons.more_horiz, color: isDark ? Colors.white : Colors.black54),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isMe, dynamic timestamp) {
    final timeString = ChatService.formatTime(timestamp);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? _primary : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: GoogleFonts.poppins(fontSize: 13, color: isMe ? Colors.white : (isDark ? Colors.white : Colors.black87))),
            const SizedBox(height: 4),
            Text(timeString, style: GoogleFonts.poppins(fontSize: 9, color: isMe ? Colors.white60 : (isDark ? Colors.white54 : Colors.black38))),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade100, 
                borderRadius: BorderRadius.circular(30)
              ),
              child: TextField(
                controller: _msgController,
                cursorColor: _primary,
                style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 44, height: 44,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: _primary),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}