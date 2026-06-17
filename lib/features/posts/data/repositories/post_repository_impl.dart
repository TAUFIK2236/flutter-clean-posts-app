import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasource/posts_remote_datasource.dart';

class PostRepositoryImpl implements PostRepository {
  final PostsRemoteDataSource remoteDataSource;

  PostRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<PostEntity>> getPosts({
    required int page,
    required int limit,
  }) async {
    try {
      final posts = await remoteDataSource.getPosts(
        page: page,
        limit: limit,
      );

      return posts;
    } catch (error) {
      final Failure failure = ErrorHandler.handle(error);
      throw failure.message;
    }
  }
}