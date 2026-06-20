import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/posts/posts_bloc.dart';
import '../../models/app_user.dart';
import '../../repositories/weather_repository.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/post_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(
              body: Center(child: Text('Профиль недоступен')));
        }
        final user = state.user;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Мой профиль'),
            actions: [
              IconButton(
                tooltip: 'Редактировать',
                onPressed: () => _showEditProfileSheet(context, state),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: BlocBuilder<PostsBloc, PostsState>(
            builder: (context, postsState) {
              final posts = postsState is PostsLoaded
                  ? postsState.posts
                      .where((post) => _isCurrentUserPost(post.author, user))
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
                            radius: 52),
                        const SizedBox(height: 12),
                        Text(user.name,
                            style: Theme.of(context).textTheme.headlineSmall),
                        Text(user.city),
                        const SizedBox(height: 8),
                        Text(user.bio, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _pickPhoto(context, state),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Выбрать фото'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Мои записи',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  if (posts.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                            'Опубликуйте текущую погоду с экрана "Погода".'),
                      ),
                    )
                  else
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
      },
    );
  }

  bool _isCurrentUserPost(AppUser author, AppUser currentUser) {
    if (author.id == currentUser.id) {
      return true;
    }
    return author.id == 'current_user' && author.name == currentUser.name;
  }

  Future<void> _pickPhoto(BuildContext context, AuthAuthenticated state) async {
    try {
      final picker = ImagePicker();
      final image =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image == null || !context.mounted) return;

      final savedPath = await _saveAvatar(image);
      if (!context.mounted) return;
      context.read<AuthBloc>().add(
            AuthProfileUpdated(
              name: state.user.name,
              city: state.user.city,
              bio: state.user.bio,
              avatarPath: savedPath,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Фото профиля обновлено')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось выбрать фото: $error')),
      );
    }
  }

  Future<String> _saveAvatar(XFile image) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final avatarsDirectory = Directory('${appDirectory.path}/avatars');
    if (!avatarsDirectory.existsSync()) {
      await avatarsDirectory.create(recursive: true);
    }

    final dotIndex = image.name.lastIndexOf('.');
    final extension = dotIndex == -1 ? '.jpg' : image.name.substring(dotIndex);
    final fileName =
        'avatar_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = File('${avatarsDirectory.path}/$fileName');
    await File(image.path).copy(savedFile.path);
    return savedFile.path;
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    AuthAuthenticated state,
  ) async {
    final nameController = TextEditingController(text: state.user.name);
    final bioController = TextEditingController(text: state.user.bio);
    var city = state.user.city;
    final cities = context.read<WeatherRepository>().supportedCities;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Редактировать профиль',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Имя'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: city,
                    decoration: const InputDecoration(labelText: 'Город'),
                    items: cities
                        .map((item) =>
                            DropdownMenuItem(value: item, child: Text(item)))
                        .toList(),
                    onChanged: (value) =>
                        setModalState(() => city = value ?? city),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bioController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'О себе'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        context.read<AuthBloc>().add(
                              AuthProfileUpdated(
                                name: nameController.text.trim(),
                                city: city,
                                bio: bioController.text.trim(),
                                avatarPath: state.user.avatarPath,
                              ),
                            );
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Сохранить'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    nameController.dispose();
    bioController.dispose();
  }
}
