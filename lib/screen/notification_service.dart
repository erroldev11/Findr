import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get current user ID
  static String? get _userId => FirebaseAuth.instance.currentUser?.uid;
  
  // Collection reference for current user
  static CollectionReference get _notificationsCollection {
    return _firestore.collection('users').doc(_userId).collection('notifications');
  }

  // Add a notification to Firestore (simplified - no time/section needed)
  static Future<void> addNotification({
    required String icon,
    required String title,
    required String message,
  }) async {
    if (_userId == null) return;
    
    try {
      await _notificationsCollection.add({
        'icon': icon,
        'title': title,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } catch (e) {
      print('Error adding notification: $e');
    }
  }

  // Stream of notifications from Firestore
  static Stream<List<Map<String, dynamic>>> getNotificationsStream() {
    if (_userId == null) return Stream.value([]);
    
    return _notificationsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'id': doc.id,
              'icon': data['icon'] ?? 'default',
              'title': data['title'] ?? '',
              'message': data['message'] ?? '',
              'isRead': data['isRead'] ?? false,
              'createdAt': data['createdAt'],
            };
          }).toList();
        });
  }

  // Get unread count stream
  static Stream<int> getUnreadCountStream() {
    if (_userId == null) return Stream.value(0);
    
    return _notificationsCollection
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark all notifications as read
  static Future<void> markAllAsRead() async {
    if (_userId == null) return;
    
    try {
      final snapshot = await _notificationsCollection.where('isRead', isEqualTo: false).get();
      for (var doc in snapshot.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      print('Error marking all as read: $e');
    }
  }

  // Clear all notifications
  static Future<void> clearAllNotifications() async {
    if (_userId == null) return;
    
    try {
      final snapshot = await _notificationsCollection.get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error clearing notifications: $e');
    }
  }
  
  // For backward compatibility with HomeScreen badge
  static bool get hasUnread => false; // Will be handled by stream now
}