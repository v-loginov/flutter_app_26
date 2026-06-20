import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/posts/posts_bloc.dart';
import '../../widgets/post_card.dart';
import '../profile/user_profile_screen.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Лента')),
      body: BlocBuilder<PostsBloc, PostsState>(
        builder: (context, state) {
          final posts = state is PostsLoaded ? state.posts : [];
          if (posts.isEmpty) {
            return const Center(child: Text('Пока нет записей'));
          }
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<PostsBloc>().add(const PostsStarted()),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final post = posts[index];
                return PostCard(
                  post: post,
                  onAuthorTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UserProfileScreen(user: post.author),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
