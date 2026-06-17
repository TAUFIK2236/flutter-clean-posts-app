import '../entities/post_entity.dart';

abstract class PostRepository {
  Future<List<PostEntity>> getPosts({
    required int page,
    required int limit,
  });
}