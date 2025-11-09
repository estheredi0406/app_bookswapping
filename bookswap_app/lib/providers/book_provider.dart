import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../models/book_model.dart';
import 'auth_provider.dart';

class BookProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider? _authProvider;
  List<Book> _allBooks = [];
  List<Book> _myBooks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Book> get allBooks => _allBooks;
  List<Book> get myBooks => _myBooks;
  List<Book> get availableBooks => _allBooks
      .where(
        (book) =>
            book.status == BookStatus.available &&
            book.ownerId != _authProvider?.user?.uid,
      )
      .toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void updateAuth(AuthProvider authProvider) {
    _authProvider = authProvider;
    if (authProvider.user != null) {
      _listenToBooks();
      _listenToMyBooks();
    }
  }

  void _listenToBooks() {
    _firestore.collection('books').snapshots().listen((snapshot) {
      _allBooks = snapshot.docs.map((doc) => Book.fromFirestore(doc)).toList();
      _allBooks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    });
  }

  void _listenToMyBooks() {
    if (_authProvider?.user == null) return;

    _firestore
        .collection('books')
        .where('ownerId', isEqualTo: _authProvider!.user!.uid)
        .snapshots()
        .listen((snapshot) {
          _myBooks = snapshot.docs
              .map((doc) => Book.fromFirestore(doc))
              .toList();
          _myBooks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          notifyListeners();
        });
  }

  Future<bool> createBook({
    required String title,
    required String author,
    required BookCondition condition,
    required XFile imageFile,
  }) async {
    if (_authProvider?.user == null) {
      print('ERROR: User is not authenticated');
      return false;
    }

    try {
      print('Starting book creation...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('Converting image to base64...');
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      final imageUrl = 'data:image/jpeg;base64,$base64Image';

      print('Image converted successfully. Size: ${bytes.length} bytes');

      print('Creating book document...');
      final book = Book(
        id: '',
        title: title,
        author: author,
        condition: condition,
        imageUrl: imageUrl,
        ownerId: _authProvider!.user!.uid,
        ownerName: _authProvider!.userModel?.displayName ?? 'Unknown',
        createdAt: DateTime.now(),
      );

      print('Saving to Firestore...');
      await _firestore.collection('books').add(book.toMap());
      print('Book saved successfully!');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      print('ERROR creating book: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Failed to create book listing: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBook({
    required String bookId,
    required String title,
    required String author,
    required BookCondition condition,
    XFile? newImageFile,
    String? existingImageUrl,
  }) async {
    try {
      print('Starting book update...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      String imageUrl = existingImageUrl ?? '';

      if (newImageFile != null) {
        print('Converting new image to base64...');
        final bytes = await newImageFile.readAsBytes();
        final base64Image = base64Encode(bytes);
        imageUrl = 'data:image/jpeg;base64,$base64Image';
        print('New image converted successfully');
      }

      print('Updating book in Firestore...');
      await _firestore.collection('books').doc(bookId).update({
        'title': title,
        'author': author,
        'condition': condition.label,
        'imageUrl': imageUrl,
      });

      print('Book updated successfully!');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      print('ERROR updating book: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Failed to update book: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBook(String bookId, String imageUrl) async {
    try {
      print('Deleting book...');
      _isLoading = true;
      notifyListeners();

      // Delete book document
      await _firestore.collection('books').doc(bookId).delete();
      print('Book document deleted');

      // Delete associated swap offers
      final swaps = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: bookId)
          .get();

      for (var doc in swaps.docs) {
        await doc.reference.delete();
      }
      print('Associated swaps deleted');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      print('ERROR deleting book: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Failed to delete book: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateBookStatus(String bookId, BookStatus status) async {
    await _firestore.collection('books').doc(bookId).update({
      'status': status.label,
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
