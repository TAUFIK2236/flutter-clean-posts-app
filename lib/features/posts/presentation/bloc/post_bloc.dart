import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import 'post_event.dart';
import 'post_state.dart';

class PostBloc extends HydratedBloc<PostEvent, PostState> {
  final GetPostsUseCase getPostsUseCase;

  PostBloc(this.getPostsUseCase) : super(PostState.initial()) {
    on<FetchPostsEvent>(_onFetchPosts);
    on<RefreshPostsEvent>(_onRefreshPosts);
  }

  Future<void> _onFetchPosts(
    FetchPostsEvent event,
    Emitter<PostState> emit,
  ) async {
    if (state.isLoading || state.isLoadingMore || state.hasReachedMax) {
      return;
    }

    try {
      if (state.posts.isEmpty) {
        emit(state.copyWith(isLoading: true, errorMessage: null));
      } else {
        emit(state.copyWith(isLoadingMore: true, errorMessage: null));
      }

      final newPosts = await getPostsUseCase(
        page: state.page,
        limit: ApiConstants.pageLimit,
      );

      if (newPosts.isEmpty) {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            hasReachedMax: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            posts: [...state.posts, ...newPosts],
            isLoading: false,
            isLoadingMore: false,
            page: state.page + 1,
          ),
        );
      }
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');

      emit(
        state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          errorMessage: message,
        ),
      );
    }
  }

  Future<void> _onRefreshPosts(
    RefreshPostsEvent event,
    Emitter<PostState> emit,
  ) async {
    emit(PostState.initial());
    add(const FetchPostsEvent());
  }

  @override
  PostState? fromJson(Map<String, dynamic> json) {
    try {
      return PostState.fromJson(json);
    } catch (_) {
      return PostState.initial();
    }
  }

  @override
  Map<String, dynamic>? toJson(PostState state) {
    return state.toJson();
  }
}
