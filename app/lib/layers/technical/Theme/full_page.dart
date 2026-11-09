import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FullPage extends StatelessWidget {
  const FullPage({
    super.key,
    required this.title,
    required this.child,
    this.fallback = '/tools',
    this.scroll = true,
    this.actions = const [],
    this.maxWidth = 760,
    this.fillHeight = false,
  });
  final String title, fallback;
  final Widget child;
  final bool scroll, fillHeight;
  final double maxWidth;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(fallback);
          }
        },
      ),
      title: Text(title),
      actions: actions,
    ),
    body: SafeArea(
      child: scroll
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth,
                      minHeight: fillHeight
                          ? (constraints.maxHeight - 40).clamp(
                              0,
                              double.infinity,
                            )
                          : 0,
                    ),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
              ),
            )
          : child,
    ),
  );
}
