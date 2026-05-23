import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_service.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'homescreen.dart';

const Color _primary = Color(0xFF2B4C59);

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      bottomNavigationBar: _buildBottomNav(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            _buildSearchBar(context),
            const Divider(height: 1, color: Colors.grey),
            Expanded(
              child: StreamBuilder<List<QueryDocumentSnapshot>>(
                stream: ChatService.getChatsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primary),
                    );
                  }

                  final chats = snapshot.data ?? [];
                  
                  final filteredChats = _searchQuery.isEmpty
                      ? chats
                      : chats.where((chat) {
                          final data = chat.data() as Map<String, dynamic>;
                          final ownerName = data['ownerName']?.toLowerCase() ?? '';
                          final carName = data['carName']?.toLowerCase() ?? '';
                          final query = _searchQuery.toLowerCase();
                          return ownerName.contains(query) || carName.contains(query);
                        }).toList();

                  if (filteredChats.isEmpty) {
                    return _buildEmpty(isDark);
                  }

                  return ListView.builder(
                    itemCount: filteredChats.length,
                    itemBuilder: (context, index) {
                      final chat = filteredChats[index];
                      final data = chat.data() as Map<String, dynamic>;
                      return _buildChatTile(context, chat.id, data);
                    },
                  );
                },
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
          Text('Chats', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Colors.black)),
          const Spacer(),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle, 
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Icon(Icons.more_horiz, color: isDark ? Colors.white : Colors.black87, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(30),
        ),
        child: TextField(
          controller: _searchController,
          cursorColor: _primary,
          style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white : Colors.black),
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: InputDecoration(
            hintText: 'Search chat...',
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey.shade400),
            prefixIcon: Icon(Icons.search, color: isDark ? Colors.white54 : Colors.grey.shade400, size: 20),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.chat_bubble_outline, size: 60, color: isDark ? Colors.white30 : Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('No messages yet', style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white54 : Colors.grey.shade400)),
          Text('Book a car to start chatting!', style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white38 : Colors.grey.shade300)),
        ],
      ),
    );
  }

  Widget _avatarFallback(String name, bool isDark) {
    return Container(
      color: _primary.withOpacity(0.2),
      child: Center(child: Text(name[0], style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: _primary))),
    );
  }

  Widget _buildChatTile(BuildContext context, String chatId, Map<String, dynamic> chat) {
    final lastMessageTime = chat['lastMessageTime'] as Timestamp?;
    final timeString = ChatService.formatTime(lastMessageTime);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: Container(
        width: 52, height: 52,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: ClipOval(
          child: chat['carImage'] != '' && chat['carImage'] != null
              ? Image.asset(chat['carImage'], fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _avatarFallback(chat['ownerName'], isDark))
              : _avatarFallback(chat['ownerName'], isDark),
        ),
      ),
      title: Text(chat['ownerName'], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
      subtitle: Text(chat['lastMessage'] ?? 'No messages', style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black45), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(timeString, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white38 : Colors.black38)),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ChatScreen(chatId: chatId),
        )).then((_) => setState(() {}));
      },
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    
    
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, Icons.home_rounded, 'Home', false, () {
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (_) => const HomeScreen(isOffline: false))
            );
          }),
          _navItem(context, Icons.chat_bubble_outline, 'Message', true, () {}),
          _navItem(context, Icons.person_outline, 'Profile', false, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, String label, bool isSelected, VoidCallback onTap) {
    
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        transform: Matrix4.translationValues(0, isSelected ? -10 : 0, 0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isSelected ? 52 : 40,
              height: isSelected ? 52 : 40,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                shape: BoxShape.circle,
                boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))] : [],
              ),
              child: Icon(icon, color: isSelected ? _primary : Colors.white.withOpacity(0.6), size: isSelected ? 26 : 22),
            ),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(fontSize: 11, color: isSelected ? Colors.white : Colors.white.withOpacity(0.5), fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}