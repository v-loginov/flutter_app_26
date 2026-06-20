import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/posts/posts_bloc.dart';
import '../../models/app_user.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/post_card.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: BlocBuilder<PostsBloc, PostsState>(
        builder: (context, state) {
          final posts = state is PostsLoaded
              ? state.posts
                  .where((post) => _isSelectedUserPost(post.author, user))
                  .toList()
              : [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    AppAvatar(
                        name: user.name,
                        avatarPath: user.avatarPath,
                        radius: 46),
                    const SizedBox(height: 12),
                    Text(user.name,
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text(user.city),
                    const SizedBox(height: 8),
                    Text(user.bio, textAlign: TextAlign.center),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Публикации', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final post in posts)
                PostCard(
                  post: post,
                  onAuthorTap: () {},
                ),
            ],
          );
        },
      ),
    );
  }

  bool _isSelectedUserPost(AppUser author, AppUser selectedUser) {
    if (author.id == selectedUser.id) {
      return true;
    }
    return author.id == 'current_user' && author.name == selectedUser.name;
  }
}
