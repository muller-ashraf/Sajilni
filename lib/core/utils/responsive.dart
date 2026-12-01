import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Responsive breakpoints and layout helpers for phones, tablets, and orientations.
abstract final class Responsive {
  static const double compactMaxWidth = 360;
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 900;

  static Size screenSize(BuildContext context) => MediaQuery.sizeOf(context);

  static double width(BuildContext context) => screenSize(context).width;

  static double height(BuildContext context) => screenSize(context).height;

  static bool isCompact(BuildContext context) => width(context) < compactMaxWidth;

  static bool isMobile(BuildContext context) => width(context) < mobileMaxWidth;

  static bool isTablet(BuildContext context) => width(context) >= mobileMaxWidth;

  static bool isLargeTablet(BuildContext context) =>
      width(context) >= tabletMaxWidth;

  static bool isLandscape(BuildContext context) {
    final size = screenSize(context);
    return size.width > size.height;
  }

  /// Horizontal screen padding adapted to device width.
  static double horizontalPadding(BuildContext context) {
    final w = width(context);
    if (w < compactMaxWidth) return 12;
    if (w < mobileMaxWidth) return 16;
    if (w < tabletMaxWidth) return 24;
    return 32;
  }

  /// Maximum readable content width for centered pages on tablets.
  static double contentMaxWidth(BuildContext context) {
    final w = width(context);
    if (w < mobileMaxWidth) return double.infinity;
    if (w < tabletMaxWidth) return 760;
    return 1040;
  }

  /// Maximum dialog width across small phones and tablets.
  static double dialogMaxWidth(BuildContext context) {
    final w = width(context);
    return math.min(w * 0.9, 460);
  }

  /// Number of grid columns based on available container width.
  static int columnsForWidth(
    double availableWidth, {
    int mobile = 1,
    int tablet = 2,
    int large = 3,
  }) {
    if (availableWidth >= 860) return large;
    if (availableWidth >= 560) return tablet;
    return mobile;
  }
}

/// Centers content on wide screens while keeping full width on mobile.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth,
  });

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final limit = maxWidth ?? Responsive.contentMaxWidth(context);
    if (!limit.isFinite) return child;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: limit),
        child: child,
      ),
    );
  }
}

/// Arranges children into adaptive columns using available width without fixed item heights.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 12,
    this.runSpacing = 12,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.largeColumns = 3,
  });

  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int mobileColumns;
  final int tabletColumns;
  final int largeColumns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.columnsForWidth(
          constraints.maxWidth,
          mobile: mobileColumns,
          tablet: tabletColumns,
          large: largeColumns,
        );

        if (columns <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}
