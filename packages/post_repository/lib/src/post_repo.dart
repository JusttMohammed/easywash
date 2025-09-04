import 'models/my_post.dart';

abstract class PostRepo {
  Future<void> createPost(MyPost post);

  Future<MyPost> getPost(String postId);

  Future<void> updatePost(MyPost post);

  Future<void> deletePost(String postId);

  Future<List<MyPost>> getUserPosts(String userId);

  Stream<List<MyPost>> getAllPostsStream();

  Future<List<MyPost>> getPostsByServiceType(List<String> serviceTypes);

  Future<List<MyPost>> getPostsByStatus(String status);

  Stream<List<MyPost>> getUserPostsStream(String userId);
}
