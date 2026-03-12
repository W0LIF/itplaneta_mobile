import 'package:flutter/material.dart';

/// A widget that attempts to size the child to a specific aspect ratio.
///
/// The widget first tries the largest width permitted by the layout
/// constraints, and then sets the height to match the aspect ratio,
/// given the width.
///
/// The widget can be constrained (e.g., if it's a child of a
/// [ConstrainedBox]), but the aspect ratio takes precedence.
///
/// {@tool snippet}
/// This example shows an [AspectRatio] with a 16:9 ratio.
///
/// ```dart
/// Widget build(BuildContext context) {
///   return Container(
///     color: Colors.blue,
///     alignment: Alignment.center,
///     width: 300.0,
///     height: 200.0,
///     child: AspectRatio(
///       aspectRatio: 16 / 9,
///       child: Container(
///         color: Colors.green,
///       ),
///     ),
///   );
/// }
/// ```
/// {@end-tool}
class AspectRatio extends StatelessWidget {
  /// Creates a widget with a specific aspect ratio.
  ///
  /// The [aspectRatio] argument must be non-null and positive.
  const AspectRatio({
    super.key,
    required this.aspectRatio,
    required this.child,
  });

  /// The aspect ratio to use.
  ///
  /// This is the ratio of width to height. For example, a 16:9 width:height
  /// aspect ratio would have a value of 16.0/9.0 = 1.7777777777777777.
  final double aspectRatio;

  /// The widget below this widget in the tree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints.tightForFinite(
        width: double.infinity,
        height: double.infinity,
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Calculate the size based on the aspect ratio
          if (constraints.maxWidth < double.infinity) {
            // If we have a max width constraint, use that to determine height
            final width = constraints.maxWidth;
            final height = width / aspectRatio;
            return SizedBox(
              width: width,
              height: height,
              child: child,
            );
          } else if (constraints.maxHeight < double.infinity) {
            // If we have a max height constraint, use that to determine width
            final height = constraints.maxHeight;
            final width = height * aspectRatio;
            return SizedBox(
              width: width,
              height: height,
              child: child,
            );
          } else {
            // If no constraints, let the child determine its own size
            return child;
          }
        },
      ),
    );
  }
}

/// Alternative implementation using AspectRatio widget (Flutter built-in)
///
/// Flutter actually has a built-in [AspectRatio] widget that does exactly this.
/// This is a wrapper around it for consistency with the React version.
class AspectRatioWidget extends StatelessWidget {
  /// Creates a widget with a specific aspect ratio using Flutter's built-in.
  ///
  /// The [aspectRatio] argument must be non-null and positive.
  const AspectRatioWidget({
    super.key,
    required this.aspectRatio,
    required this.child,
  });

  /// The aspect ratio to use.
  final double aspectRatio;

  /// The widget below this widget in the tree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FlutterAspectRatio(
      aspectRatio: aspectRatio,
      child: child,
    );
  }
}

// Alias for Flutter's built-in AspectRatio
typedef FlutterAspectRatio = AspectRatio;