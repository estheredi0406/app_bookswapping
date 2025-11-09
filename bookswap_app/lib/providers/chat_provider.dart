import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import 'auth_provider.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider? _authProvider;
  List<Chat> _chats = [];
  bool _isLoading = false;

  List<Chat> get chats => _chats;
  bool get isLoading => _isLoading;

  void updateAuth(AuthProvider authProvider) {
    _authProvider = authProvider;
    if (authProvider.user != null) {
      _listenToChats();
    }
  }

  void _listenToChats() {
    if (_authProvider?.user == null) return;

    _firestore
        .collection('chats')
        .where('participants', arrayContains: _authProvider!.user!.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .listen((snapshot) {
          _chats = snapshot.docs.map((doc) => Chat.fromFirestore(doc)).toList();
          notifyListeners();
        });
  }

  Future<String?> getOrCreateChat(
    String otherUserId,
    String otherUserName,
  ) async {
    if (_authProvider?.user == null) return null;

    try {
      final currentUserId = _authProvider!.user!.uid;
      final currentUserName =
          _authProvider!.userModel?.displayName ?? 'Unknown';

      // Check if chat already exists
      final existingChats = await _firestore
          .collection('chats')
          .where('participants', arrayContains: currentUserId)
          .get();

      for (var doc in existingChats.docs) {
        final chat = Chat.fromFirestore(doc);
        if (chat.participants.contains(otherUserId)) {
          return doc.id;
        }
      }

      // Create new chat
      final chatData = {
        'participants': [currentUserId, otherUserId],
        'participantNames': {
          currentUserId: currentUserName,
          otherUserId: otherUserName,
        },
        'lastMessage': '',
        'lastMessageTime': Timestamp.now(),
        'createdAt': Timestamp.now(),
      };

      final chatDoc = await _firestore.collection('chats').add(chatData);
      return chatDoc.id;
    } catch (e) {
      debugPrint('Error creating chat: $e');
      return null;
    }
  }

  Stream<List<Message>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList(),
        );
  }

  Future<void> sendMessage(String chatId, String text) async {
    if (_authProvider?.user == null || text.trim().isEmpty) return;

    try {
      final message = Message(
        id: '',
        senderId: _authProvider!.user!.uid,
        text: text.trim(),
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(message.toMap());

      // Update last message in chat document
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': text.trim(),
        'lastMessageTime': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
  }

  Future<Chat?> getChatById(String chatId) async {
    try {
      final doc = await _firestore.collection('chats').doc(chatId).get();
      if (doc.exists) {
        return Chat.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting chat: $e');
      return null;
    }
  }
}
