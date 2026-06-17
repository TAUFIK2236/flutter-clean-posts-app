import 'core/network/dio_client.dart';
import 'features/posts/data/datasource/posts_remote_datasource.dart';
import 'features/posts/data/repositories/post_repository_impl.dart';
import 'features/posts/domain/repositories/post_repository.dart';
import 'features/posts/domain/usecases/get_posts_usecase.dart';
import 'features/posts/presentation/bloc/post_bloc.dart';

class InjectionContainer {
  late final DioClient dioClient;
  late final PostsRemoteDataSource postsRemoteDataSource;
  late final PostRepository postRepository;
  late final GetPostsUseCase getPostsUseCase;

  InjectionContainer() {
    dioClient = DioClient();

    postsRemoteDataSource = PostsRemoteDataSourceImpl(dioClient);

    postRepository = PostRepositoryImpl(postsRemoteDataSource);

    getPostsUseCase = GetPostsUseCase(postRepository);
  }

  PostBloc createPostBloc() {
    return PostBloc(getPostsUseCase);
  }
}

final injectionContainer = InjectionContainer();