import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/my_post.dart';

class MyPostEntity {
  final String id;
  final String userId;
  final String title;
  final String description;
  final double price;
  final String location;
  final String status;
  final List<String> serviceType;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? providerId;
  final List<String> images;

  const MyPostEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.price,
    required this.location,
    required this.status,
    required this.serviceType,
    required this.createdAt,
    this.updatedAt,
    this.providerId,
    this.images = const [],
  });

  Map<String, Object?> toDocument() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'price': price,
      'location': location,
      'status': status,
      'serviceType': serviceType,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'providerId': providerId,
      'images': images,
    };
  }

  static MyPostEntity fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MyPostEntity(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      location: data['location'] ?? '',
      status: data['status'] ?? 'pending',
      serviceType: List<String>.from(data['serviceType'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      providerId: data['providerId'],
      images: List<String>.from(data['images'] ?? []),
    );
  }

  MyPost toModel() {
    return MyPost(
      id: id,
      userId: userId,
      title: title,
      description: description,
      price: price,
      location: location,
      status: status,
      serviceType: serviceType,
      createdAt: createdAt,
      updatedAt: updatedAt,
      providerId: providerId,
      images: images,
    );
  }

  static MyPostEntity fromModel(MyPost post) {
    return MyPostEntity(
      id: post.id,
      userId: post.userId,
      title: post.title,
      description: post.description,
      price: post.price,
      location: post.location,
      status: post.status,
      serviceType: post.serviceType,
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
      providerId: post.providerId,
      images: post.images,
    );
  }
}
