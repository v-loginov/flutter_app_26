import 'dart:io';

import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.avatarPath,
    this.radius = 28,
  });

  final String name;
  final String? avatarPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = avatarPath;
    final imageFile = path == null ? null : File(path);
    final imageExists = imageFile?.existsSync() ?? false;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: imageExists ? FileImage(imageFile!) : null,
      child: imageExists
          ? null
          : Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.75,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
