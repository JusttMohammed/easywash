import 'package:cloud_firestore/cloud_firestore.dart';
import 'post_repo.dart';
import 'models/my_post.dart';
import 'entities/my_post_entity.dart';

class FirebasePostRepository implements PostRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _postsCollection => _firestore.collection('posts');

  @override
  Future<void> createPost(MyPost post) async {
    try {
      final postEntity = post.toEntity();
      await _postsCollection.doc(post.id).set(postEntity.toDocument());
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  @override
  Future<MyPost> getPost(String postId) async {
    try {
      final doc = await _postsCollection.doc(postId).get();

      if (!doc.exists) {
        throw Exception('Post not found');
      }

      return MyPostEntity.fromDocument(doc).toModel();
    } catch (e) {
      throw Exception('Failed to get post: $e');
    }
  }

  @override
  Future<void> updatePost(MyPost post) async {
    try {
      final postEntity = post.copyWith(updatedAt: DateTime.now()).toEntity();
      await _postsCollection.doc(post.id).update(postEntity.toDocument());
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await _postsCollection.doc(postId).delete();
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }

  @override
  Future<List<MyPost>> getUserPosts(String userId) async {
    try {
      final querySnapshot = await _postsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MyPostEntity.fromDocument(doc).toModel())
          .toList();
    } catch (e) {
      throw Exception('Failed to get user posts: $e');
    }
  }

  @override
  Stream<List<MyPost>> getAllPostsStream() {
    return _postsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MyPostEntity.fromDocument(doc).toModel())
            .toList());
  }

  @override
  Future<List<MyPost>> getPostsByServiceType(List<String> serviceTypes) async {
    try {
      final querySnapshot = await _postsCollection
          .where('serviceType', arrayContainsAny: serviceTypes)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MyPostEntity.fromDocument(doc).toModel())
          .toList();
    } catch (e) {
      throw Exception('Failed to get posts by service type: $e');
    }
  }

  @override
  Future<List<MyPost>> getPostsByStatus(String status) async {
    try {
      final querySnapshot = await _postsCollection
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MyPostEntity.fromDocument(doc).toModel())
          .toList();
    } catch (e) {
      throw Exception('Failed to get posts by status: $e');
    }
  }

  @override
  Stream<List<MyPost>> getUserPostsStream(String userId) {
    return _postsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MyPostEntity.fromDocument(doc).toModel())
            .toList());
  }
}
