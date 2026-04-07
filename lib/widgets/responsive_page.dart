import 'package:flutter/material.dart';

/// A small responsive wrapper that centers content and constrains max width.
/// Use this in pages to ensure consistent layout on phones and larger screens.
class ResponsivePage extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const ResponsivePage({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final horizontal = padding ?? const EdgeInsets.symmetric(horizontal: 16.0);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: horizontal,
            child: child,
          ),
        ),
      ),
    );
  }
}
