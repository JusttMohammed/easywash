import '../entities/my_post_entity.dart';

class MyPost {
  final String id;
  final String userId;
  final String title;
  final String description;
  final double price;
  final String location;
  final String status; // pending, accepted, in_progress, completed, cancelled
  final List<String>
      serviceType; // dry_cleaning, wash_fold, car_wash, home_cleaning, etc.
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? providerId; // ID of service provider who accepted the job
  final List<String> images; // Image URLs

  const MyPost({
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

  static final empty = MyPost(
    id: '',
    userId: '',
    title: '',
    description: '',
    price: 0.0,
    location: '',
    status: 'pending',
    serviceType: const [],
    createdAt: DateTime.now(),
  );

  bool get isEmpty => this == MyPost.empty;
  bool get isNotEmpty => this != MyPost.empty;

  MyPost copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    double? price,
    String? location,
    String? status,
    List<String>? serviceType,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? providerId,
    List<String>? images,
  }) {
    return MyPost(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      location: location ?? this.location,
      status: status ?? this.status,
      serviceType: serviceType ?? this.serviceType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      providerId: providerId ?? this.providerId,
      images: images ?? this.images,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyPost && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MyPost(id: $id, title: $title, status: $status)';
  }

  MyPostEntity toEntity() {
    return MyPostEntity(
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

  static MyPost fromEntity(MyPostEntity entity) {
    return MyPost(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      description: entity.description,
      price: entity.price,
      location: entity.location,
      status: entity.status,
      serviceType: entity.serviceType,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      providerId: entity.providerId,
      images: entity.images,
    );
  }
}
