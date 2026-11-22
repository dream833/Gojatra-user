import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

/// GetX Controller for the Premium Swipe-to-Proceed Button
class SwipeProceedButtonController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final dragPosition = 0.0.obs;
  final isCompleted = false.obs;
  final isDragging = false.obs;

  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void onInit() {
    super.onInit();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  void onDragStart(DragStartDetails details) {
    if (isCompleted.value) return;
    _resetController.stop();
    isDragging.value = true;
  }

  void onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (isCompleted.value) return;
    final next = dragPosition.value + details.delta.dx;
    dragPosition.value = next.clamp(0.0, maxDrag);
  }

  void onDragEnd(DragEndDetails details, double maxDrag, VoidCallback onConfirm) {
    if (isCompleted.value) return;

    // Threshold: 72% of full track width triggers confirm
    if (dragPosition.value >= maxDrag * 0.72) {
      dragPosition.value = maxDrag;
      isCompleted.value = true;
      isDragging.value = false;
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 140), () {
        onConfirm();
      });
    } else {
      // Spring back to start
      final start = dragPosition.value;
      _resetAnimation = Tween<double>(begin: start, end: 0.0).animate(
        CurvedAnimation(parent: _resetController, curve: Curves.easeOutBack),
      )..addListener(() {
          dragPosition.value = _resetAnimation.value;
        });
      _resetController.forward(from: 0.0).then((_) {
        isDragging.value = false;
      });
    }
  }

  void reset() {
    _resetController.stop();
    dragPosition.value = 0.0;
    isCompleted.value = false;
    isDragging.value = false;
  }

  @override
  void onClose() {
    _resetController.dispose();
    super.onClose();
  }
}

/// Ultra-Premium Tactile Swipe-to-Proceed Button
/// Replaces the generic button with a luxurious, interactive slide-to-confirm control:
/// - Pill Track: Deep Forest Green (#075B30) with subtle gradient & inner glow
/// - Text: "Proceed to ride ›››" with smooth fade-out as knob is dragged
/// - Knob: Tactile white circular thumb with deep green arrow & drop shadow
/// - Haptics: Heavy impact feedback upon completion
class PremiumSwipeProceedButton extends GetView<SwipeProceedButtonController> {
  final VoidCallback onProceed;
  final String label;

  const PremiumSwipeProceedButton({
    super.key,
    required this.onProceed,
    this.label = 'Proceed to ride',
  });

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    final ctrl = Get.isRegistered<SwipeProceedButtonController>()
        ? Get.find<SwipeProceedButtonController>()
        : Get.put(SwipeProceedButtonController());

    final buttonHeight = 56.h;
    final knobSize = 48.w;
    final horizontalPadding = 4.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final maxDrag = (totalWidth - knobSize - (horizontalPadding * 2)).clamp(0.0, double.infinity);

        return Container(
          width: totalWidth,
          height: buttonHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF064E29), // Rich deep forest green
                Color(0xFF0A6B3A), // Slightly vibrant emerald accent
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepForestGreen.withOpacity(0.32),
                blurRadius: 16.r,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.14),
              width: 1.0,
            ),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // 1. Dynamic filled progress trail behind knob
              Obx(() {
                final currentPos = ctrl.dragPosition.value;
                final fillWidth = currentPos + knobSize + horizontalPadding;
                return Container(
                  width: fillWidth.clamp(0.0, totalWidth),
                  height: buttonHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28.r),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0FA953).withOpacity(0.35),
                        const Color(0xFF159447).withOpacity(0.18),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                );
              }),

              // 2. Centered Label & Chevron Arrows
              Positioned.fill(
                child: Obx(() {
                  final progress = maxDrag > 0 ? (ctrl.dragPosition.value / maxDrag) : 0.0;
                  final textOpacity = (1.0 - (progress * 1.6)).clamp(0.0, 1.0);

                  return Opacity(
                    opacity: textOpacity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: 32.w), // Offset for left knob
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        // Triple subtle chevrons
                        Icon(
                          Iconsax.arrow_right_3,
                          size: 14.sp,
                          color: Colors.white.withOpacity(0.7),
                        ),
                        Icon(
                          Iconsax.arrow_right_3,
                          size: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ],
                    ),
                  );
                }),
              ),

              // 3. Sliding Circular Knob (Draggable)
              Obx(() {
                final pos = ctrl.dragPosition.value;
                final isDone = ctrl.isCompleted.value;

                return Positioned(
                  left: horizontalPadding + pos,
                  child: GestureDetector(
                    onHorizontalDragStart: ctrl.onDragStart,
                    onHorizontalDragUpdate: (details) =>
                        ctrl.onDragUpdate(details, maxDrag),
                    onHorizontalDragEnd: (details) =>
                        ctrl.onDragEnd(details, maxDrag, onProceed),
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.24),
                            blurRadius: 10.r,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: isDone
                              ? Icon(
                                  Icons.check_rounded,
                                  key: const ValueKey('check'),
                                  color: AppColors.deepForestGreen,
                                  size: 26.sp,
                                )
                              : Icon(
                                  Iconsax.arrow_right_3,
                                  key: const ValueKey('arrow'),
                                  color: AppColors.deepForestGreen,
                                  size: 20.sp,
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
