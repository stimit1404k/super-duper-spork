// lib/presentation/widgets/custom_app_bar.dart

import 'package:flutter/material.dart';

/// A reusable, custom AppBar widget.
///
/// This widget implements [PreferredSizeWidget] so it can be used directly
/// in a Scaffold's `appBar` property, ensuring it has the correct height.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to be displayed in the AppBar.
  final String title;

  /// An optional list of widgets to display after the title.
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    // Uses the standard AppBar widget, allowing for easy customization
    // while conforming to Material Design guidelines.
    return AppBar(
      title: Text(title),
      actions: actions,
    );
  }

  /// Specifies the preferred size of the AppBar.
  /// `kToolbarHeight` is a constant provided by Flutter for the default
  /// height of a toolbar.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
