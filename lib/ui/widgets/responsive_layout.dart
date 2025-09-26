import 'package:flutter/material.dart';

class Breakpoints {
  static const double tablet = 700;
  static const double desktop = 1100;
}

class ResponsiveMaxWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveMaxWidth({super.key, required this.child, this.maxWidth = 900});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width > Breakpoints.tablet ? 24.0 : 16.0;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(padding: EdgeInsets.all(pad), child: child),
          ),
        );
      },
    );
  }
}

class ResponsiveAuthScaffold extends StatelessWidget {
  final String title;
  final Widget form;
  final String? subtitle;

  const ResponsiveAuthScaffold({super.key, required this.title, required this.form, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            final image = Icon(Icons.fitness_center_rounded, size: isLandscape ? 140 : 100, color: Theme.of(context).colorScheme.primary);

            final left = Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                image,
                const SizedBox(height: 12),
                Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
                ]
              ],
            );

            final content = ResponsiveMaxWidth(child: form);

            if (isLandscape) {
              return Row(
                children: [
                  Expanded(child: Center(child: left)),
                  const VerticalDivider(width: 1),
                  Expanded(child: content),
                ],
              );
            }
            return ListView(
              children: [
                const SizedBox(height: 24),
                Center(child: left),
                const SizedBox(height: 24),
                content,
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}
