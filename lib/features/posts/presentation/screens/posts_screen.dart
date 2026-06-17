import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';

class PostsScreen extends StatefulWidget {
  final PostBloc postBloc;

  const PostsScreen({super.key, required this.postBloc});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    if (widget.postBloc.state.posts.isEmpty) {
      widget.postBloc.add(const FetchPostsEvent());
    }

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final currentPosition = _scrollController.position.pixels;
    final maxPosition = _scrollController.position.maxScrollExtent;

    if (currentPosition >= maxPosition - 200) {
      widget.postBloc.add(const FetchPostsEvent());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.postBloc.close();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    widget.postBloc.add(const RefreshPostsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.postBloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Posts App'),
          actions: [
            IconButton(
              onPressed: () {
                widget.postBloc.add(const RefreshPostsEvent());
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: BlocConsumer<PostBloc, PostState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            if (state.isLoading && state.posts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.posts.isEmpty) {
              return const Center(child: Text('No posts found'));
            }

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: state.posts.length + 1,
                itemBuilder: (context, index) {
                  if (index == state.posts.length) {
                    if (state.hasReachedMax) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('No more posts')),
                      );
                    }

                    if (state.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    return const SizedBox.shrink();
                  }

                  final post = state.posts[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          post.id.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        post.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(post.body),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
