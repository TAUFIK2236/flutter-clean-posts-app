import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/post_model.dart';

abstract class PostsRemoteDataSource {
  Future<List<PostModel>> getPosts({
    required int page,
    required int limit,
  });
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  final DioClient dioClient;

  PostsRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<PostModel>> getPosts({
    required int page,
    required int limit,
  }) async {
    final response = await dioClient.get(
      ApiConstants.postsEndpoint,
      queryParameters: {
        '_page': page,
        '_limit': limit,
      },
    );

    final List<dynamic> data = response.data;

    return data.map((json) {
      return PostModel.fromJson(json);
    }).toList();
  }
}