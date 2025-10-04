import 'package:flutter/material.dart';

class WellnessCard extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onTap;
  final List<Widget>? actions;
  final EdgeInsets padding;
  final double elevation;
  final Color? backgroundColor;
  final Widget? trailing;
  final bool isLoading;

  const WellnessCard({
    super.key,
    required this.title,
    required this.child,
    this.onTap,
    this.actions,
    this.padding = const EdgeInsets.all(16.0),
    this.elevation = 2.0,
    this.backgroundColor,
    this.trailing,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: elevation,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      color: backgroundColor ?? theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Padding(
                padding: padding,
                child: child,
              ),
          ],
        ),
      ),
    );
  }
}
