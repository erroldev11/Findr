import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get current user ID
  static String? get _userId => FirebaseAuth.instance.currentUser?.uid;
  
  // Get chat collection reference for current user
  static CollectionReference get _chatsCollection {
    return _firestore.collection('users').doc(_userId).collection('chats');
  }

  // Get messages subcollection reference for a specific chat
  static CollectionReference _getMessagesCollection(String chatId) {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('chats')
        .doc(chatId)
        .collection('messages');
  }

  // Add a new chat
  static Future<void> addChat({
    required String ownerName,
    required String ownerColor,
    required String carName,
    required String carImage,
  }) async {
    if (_userId == null) return;

    // Check if chat already exists
    final existing = await _chatsCollection
        .where('carName', isEqualTo: carName)
        .get();
    
    if (existing.docs.isNotEmpty) return;

    // Create new chat document
    await _chatsCollection.add({
      'ownerName': ownerName,
      'ownerColor': ownerColor,
      'carName': carName,
      'carImage': carImage,
      'lastMessage': 'Your car is on the way! It will arrive shortly.',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Send a message
  static Future<void> sendMessage(String chatId, String message) async {
    if (_userId == null) return;

    final time = DateTime.now();
    
    // Add message to messages subcollection
    await _getMessagesCollection(chatId).add({
      'text': message,
      'isMe': true,
      'timestamp': Timestamp.fromDate(time),
      'isRead': false,
    });

    // Update chat's last message
    await _chatsCollection.doc(chatId).update({
      'lastMessage': 'You: $message',
      'lastMessageTime': Timestamp.fromDate(time),
    });
  }

  // Add bot reply
  static Future<void> addBotReply(String chatId, String reply) async {
    if (_userId == null) return;

    final time = DateTime.now();
    
    await _getMessagesCollection(chatId).add({
      'text': reply,
      'isMe': false,
      'timestamp': Timestamp.fromDate(time),
      'isRead': true,
    });

    await _chatsCollection.doc(chatId).update({
      'lastMessage': reply,
      'lastMessageTime': Timestamp.fromDate(time),
    });
  }

  // Stream of chats
  static Stream<List<QueryDocumentSnapshot>> getChatsStream() {
    if (_userId == null) return Stream.value([]);
    
    return _chatsCollection
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // Stream of messages for a specific chat
  static Stream<List<QueryDocumentSnapshot>> getMessagesStream(String chatId) {
    if (_userId == null) return Stream.value([]);
    
    return _getMessagesCollection(chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // Format time for display
  static String formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    
    DateTime date;
    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else {
      date = timestamp;
    }
    
    final now = DateTime.now();
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final min = date.minute.toString().padLeft(2, '0');
    final ampm = date.hour >= 12 ? 'pm' : 'am';
    
    // If today, show time only
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return '$hour:$min $ampm';
    }
    
    // If yesterday
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (date.day == yesterday.day && date.month == yesterday.month && date.year == yesterday.year) {
      return 'Yesterday';
    }
    
    // Otherwise show date
    return '${date.month}/${date.day}';
  }
}