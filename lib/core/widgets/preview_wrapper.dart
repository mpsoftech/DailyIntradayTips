import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import '../theme/app_theme.dart';

class PreviewWrapper extends StatelessWidget {
  final Widget child;
  final List<Override> overrides;
  final bool useScaffold;

  const PreviewWrapper({
    super.key,
    required this.child,
    this.overrides = const [],
    this.useScaffold = true,
  });

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.dark,
        debugShowCheckedModeBanner: false,
        home: useScaffold ? Scaffold(body: child) : child,
      ),
    );
  }
}
