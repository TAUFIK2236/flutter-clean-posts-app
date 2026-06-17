import 'package:equatable/equatable.dart';

import '../../domain/entities/post_entity.dart';

class PostState extends Equatable {
  final List<PostEntity> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final int page;
  final String? errorMessage;

  const PostState({
    required this.posts,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasReachedMax,
    required this.page,
    this.errorMessage,
  });

  factory PostState.initial() {
    return const PostState(
      posts: [],
      isLoading: false,
      isLoadingMore: false,
      hasReachedMax: false,
      page: 1,
      errorMessage: null,
    );
  }

  PostState copyWith({
    List<PostEntity>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasReachedMax,
    int? page,
    String? errorMessage,
  }) {
    return PostState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      page: page ?? this.page,
      errorMessage: errorMessage,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'posts': posts
          .map((post) => {
                'id': post.id,
                'title': post.title,
                'body': post.body,
              })
          .toList(),
      'isLoading': false,
      'isLoadingMore': false,
      'hasReachedMax': hasReachedMax,
      'page': page,
      'errorMessage': null,
    };
  }

  factory PostState.fromJson(Map<String, dynamic> json) {
    final postsJson = json['posts'] as List<dynamic>? ?? [];

    return PostState(
      posts: postsJson
          .map(
            (post) => PostEntity(
              id: post['id'],
              title: post['title'],
              body: post['body'],
            ),
          )
          .toList(),
      isLoading: false,
      isLoadingMore: false,
      hasReachedMax: json['hasReachedMax'] ?? false,
      page: json['page'] ?? 1,
      errorMessage: null,
    );
  }



  @override
  List<Object?> get props => [
        posts,
        isLoading,
        isLoadingMore,
        hasReachedMax,
        page,
        errorMessage,
      ];
}  