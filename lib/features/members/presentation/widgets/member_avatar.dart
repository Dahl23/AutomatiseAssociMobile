import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/entities/member.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({required this.member, this.radius = 24, super.key});

  final Member? member;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photoPath = member?.photoPath;
    final initials = _initials(member?.name ?? '?');

    if (photoPath != null && File(photoPath).existsSync()) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(photoPath)),
      );
    }

    return CircleAvatar(radius: radius, child: Text(initials));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.characters.first.toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}
