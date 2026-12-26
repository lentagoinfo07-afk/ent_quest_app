import 'package:flutter/material.dart';

import '../state/qadam_controller.dart';
import '../tutor/tutor_screen.dart';

/// Both the centre tab and older paragraph routes open the same tutor.
class BarysScreen extends StatelessWidget {
  const BarysScreen({super.key, required this.controller, this.topic});

  final QadamController controller;
  final String? topic;

  @override
  Widget build(BuildContext context) {
    final id = topic;
    if (id == null) return TutorScreen(controller: controller);

    final lesson = controller.content?.lessons
        .where((lesson) => lesson.id == id)
        .firstOrNull;
    final section = id.startsWith('p:') ? 'h5:${id.substring(2)}' : id;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: TutorScreen(
              controller: controller,
              initialSubject: lesson?.subject ?? 'history',
              initialContext: lesson?.ids.firstOrNull ?? section,
            ),
          ),
        ),
      ),
    );
  }
}
