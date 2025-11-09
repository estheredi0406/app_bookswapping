import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/swap_model.dart';
import '../models/book_model.dart';
import 'auth_provider.dart';

class SwapProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider? _authProvider;
  List<SwapOffer> _sentOffers = [];
  List<SwapOffer> _receivedOffers = [];
  bool _isLoading = false;

  List<SwapOffer> get sentOffers => _sentOffers;
  List<SwapOffer> get receivedOffers => _receivedOffers;
  bool get isLoading => _isLoading;

  void updateAuth(AuthProvider authProvider) {
    _authProvider = authProvider;
    if (authProvider.user != null) {
      _listenToSentOffers();
      _listenToReceivedOffers();
    }
  }

  void _listenToSentOffers() {
    if (_authProvider?.user == null) return;

    _firestore
        .collection('swaps')
        .where('requesterId', isEqualTo: _authProvider!.user!.uid)
        .snapshots()
        .listen((snapshot) {
          _sentOffers = snapshot.docs
              .map((doc) => SwapOffer.fromFirestore(doc))
              .toList();
          _sentOffers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          notifyListeners();
        });
  }

  void _listenToReceivedOffers() {
    if (_authProvider?.user == null) return;

    _firestore
        .collection('swaps')
        .where('ownerId', isEqualTo: _authProvider!.user!.uid)
        .snapshots()
        .listen((snapshot) {
          _receivedOffers = snapshot.docs
              .map((doc) => SwapOffer.fromFirestore(doc))
              .toList();
          _receivedOffers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          notifyListeners();
        });
  }

  Future<bool> createSwapOffer({required Book book}) async {
    if (_authProvider?.user == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      // Optional: check if user already has a pending offer
      final existingOffersQuery = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: book.id)
          .where('requesterId', isEqualTo: _authProvider!.user!.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingOffersQuery.docs.isNotEmpty) {
        debugPrint('You already have a pending offer for this book.');
        _isLoading = false;
        notifyListeners();
        return true; // <--- treat as success to avoid false negative
      }

      final swapOffer = SwapOffer(
        id: '',
        bookId: book.id,
        bookTitle: book.title,
        bookImageUrl: book.imageUrl,
        requesterId: _authProvider!.user!.uid,
        requesterName: _authProvider!.userModel?.displayName ?? 'Unknown',
        ownerId: book.ownerId,
        ownerName: book.ownerName,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('swaps').add(swapOffer.toMap());

      // Update book status to pending
      await _firestore.collection('books').doc(book.id).update({
        'status': BookStatus.pending.label,
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stack) {
      debugPrint('Error creating swap offer: $e');
      debugPrint('$stack');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptSwapOffer(SwapOffer offer) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Update swap status
      await _firestore.collection('swaps').doc(offer.id).update({
        'status': SwapStatus.accepted.label,
      });

      // Update book status
      await _firestore.collection('books').doc(offer.bookId).update({
        'status': BookStatus.swapped.label,
      });

      // Reject all other pending offers for this book
      final otherOffers = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: offer.bookId)
          .where('status', isEqualTo: 'pending')
          .get();

      for (var doc in otherOffers.docs) {
        if (doc.id != offer.id) {
          await doc.reference.update({'status': SwapStatus.rejected.label});
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error accepting swap offer: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectSwapOffer(SwapOffer offer) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Update swap status
      await _firestore.collection('swaps').doc(offer.id).update({
        'status': SwapStatus.rejected.label,
      });

      // Check if there are any other pending offers for this book
      final pendingOffers = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: offer.bookId)
          .where('status', isEqualTo: 'pending')
          .get();

      // If no pending offers remain, set book back to available
      if (pendingOffers.docs.isEmpty) {
        await _firestore.collection('books').doc(offer.bookId).update({
          'status': BookStatus.available.label,
        });
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error rejecting swap offer: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> cancelSwapOffer(SwapOffer offer) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Delete the swap offer
      await _firestore.collection('swaps').doc(offer.id).delete();

      // Check if there are any other pending offers for this book
      final pendingOffers = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: offer.bookId)
          .where('status', isEqualTo: 'pending')
          .get();

      // If no pending offers remain, set book back to available
      if (pendingOffers.docs.isEmpty) {
        await _firestore.collection('books').doc(offer.bookId).update({
          'status': BookStatus.available.label,
        });
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error canceling swap offer: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
}
