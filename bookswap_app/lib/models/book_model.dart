import 'package:cloud_firestore/cloud_firestore.dart';

enum BookCondition {
  newBook('New'),
  likeNew('Like New'),
  good('Good'),
  used('Used');

  final String label;
  const BookCondition(this.label);

  static BookCondition fromString(String value) {
    return BookCondition.values.firstWhere(
      (condition) => condition.label == value,
      orElse: () => BookCondition.good,
    );
  }
}

enum BookStatus {
  available('available'),
  pending('pending'),
  swapped('swapped');

  final String label;
  const BookStatus(this.label);

  static BookStatus fromString(String value) {
    return BookStatus.values.firstWhere(
      (status) => status.label == value,
      orElse: () => BookStatus.available,
    );
  }
}

class Book {
  final String id;
  final String title;
  final String author;
  final BookCondition condition;
  final String imageUrl;
  final String ownerId;
  final String ownerName;
  final BookStatus status;
  final DateTime createdAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.condition,
    required this.imageUrl,
    required this.ownerId,
    required this.ownerName,
    this.status = BookStatus.available,
    required this.createdAt,
  });

  factory Book.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Book(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      condition: BookCondition.fromString(data['condition'] ?? 'Good'),
      imageUrl: data['imageUrl'] ?? '',
      ownerId: data['ownerId'] ?? '',
      ownerName: data['ownerName'] ?? '',
      status: BookStatus.fromString(data['status'] ?? 'available'),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'condition': condition.label,
      'imageUrl': imageUrl,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'status': status.label,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Book copyWith({
    String? id,
    String? title,
    String? author,
    BookCondition? condition,
    String? imageUrl,
    String? ownerId,
    String? ownerName,
    BookStatus? status,
    DateTime? createdAt,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      condition: condition ?? this.condition,
      imageUrl: imageUrl ?? this.imageUrl,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
