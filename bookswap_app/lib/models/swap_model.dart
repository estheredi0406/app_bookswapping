import 'package:cloud_firestore/cloud_firestore.dart';

enum SwapStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected');

  final String label;
  const SwapStatus(this.label);

  static SwapStatus fromString(String value) {
    return SwapStatus.values.firstWhere(
      (status) => status.label == value,
      orElse: () => SwapStatus.pending,
    );
  }
}

class SwapOffer {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookImageUrl;
  final String requesterId;
  final String requesterName;
  final String ownerId;
  final String ownerName;
  final SwapStatus status;
  final DateTime createdAt;

  SwapOffer({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookImageUrl,
    required this.requesterId,
    required this.requesterName,
    required this.ownerId,
    required this.ownerName,
    this.status = SwapStatus.pending,
    required this.createdAt,
  });

  factory SwapOffer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SwapOffer(
      id: doc.id,
      bookId: data['bookId'] ?? '',
      bookTitle: data['bookTitle'] ?? '',
      bookImageUrl: data['bookImageUrl'] ?? '',
      requesterId: data['requesterId'] ?? '',
      requesterName: data['requesterName'] ?? '',
      ownerId: data['ownerId'] ?? '',
      ownerName: data['ownerName'] ?? '',
      status: SwapStatus.fromString(data['status'] ?? 'pending'),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookImageUrl': bookImageUrl,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'status': status.label,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
