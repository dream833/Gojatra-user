import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// GetX controller managing the continuous shimmer sheen animation
class ShimmerAnimationController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void onInit() {
    super.onInit();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    controller.repeat();
  }

  void start() {
    if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  void stop() {
    if (controller.isAnimating) {
      controller.stop();
    }
  }

  @override
  void onClose() {
    controller.dispose();
    super.onClose();
  }
}

/// Premium shimmer effect widget for skeleton loaders.
/// Implemented as `GetView<ShimmerAnimationController>` (zero StatefulWidget).
class AppShimmer extends GetView<ShimmerAnimationController> {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  const AppShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  @override
  ShimmerAnimationController get controller =>
      Get.isRegistered<ShimmerAnimationController>()
          ? Get.find<ShimmerAnimationController>()
          : Get.put(ShimmerAnimationController());

  @override
  Widget build(BuildContext context) {
    // Warm ivory & soft glow palette
    final base = baseColor ?? const Color(0xFFEBE7DC);
    final highlight = highlightColor ?? const Color(0xFFFAF8F3);

    return AnimatedBuilder(
      animation: controller.controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: const Alignment(-1.2, -0.3),
              end: const Alignment(1.2, 0.3),
              colors: [
                base,
                highlight,
                base,
              ],
              stops: const [0.2, 0.5, 0.8],
              transform: _SlidingGradientTransform(
                slidePercent: controller.controller.value,
              ),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: child,
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final translation = bounds.width * (slidePercent * 2.5 - 1.25);
    return Matrix4.translationValues(translation, 0.0, 0.0);
  }
}

/// Helper container representing an individual skeleton block
class ShimmerBox extends GetView<ShimmerAnimationController> {
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxShape shape;
  final EdgeInsetsGeometry? margin;
  final Color? color;

  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.shape = BoxShape.rectangle,
    this.margin,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFEBE7DC),
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(borderRadius),
      ),
    );
  }
}
