import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

class SlideToBookController extends GetxController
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
      duration: const Duration(milliseconds: 240),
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

    if (dragPosition.value >= maxDrag * 0.70) {
      dragPosition.value = maxDrag;
      isCompleted.value = true;
      isDragging.value = false;
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 120), () {
        onConfirm();
        // Reset after confirmed for future uses
        Future.delayed(const Duration(milliseconds: 400), () {
          reset();
        });
      });
    } else {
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

class SlideToBookButton extends GetView<SlideToBookController> {
  final VoidCallback onConfirm;
  final String serviceName;
  final double fare;

  const SlideToBookButton({
    super.key,
    required this.onConfirm,
    required this.serviceName,
    required this.fare,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<SlideToBookController>()
        ? Get.find<SlideToBookController>()
        : Get.put(SlideToBookController());

    final buttonHeight = 54.h;
    final knobSize = 46.w;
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
            // Track gradient: low opacity on left, solid vibrant forest green on right
            gradient: LinearGradient(
              colors: [
                AppColors.deepForestGreen.withOpacity(0.18),
                AppColors.deepForestGreen.withOpacity(0.55),
                AppColors.deepForestGreen,
              ],
              stops: const [0.0, 0.45, 1.0],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepForestGreen.withOpacity(0.28),
                blurRadius: 14.r,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: AppColors.deepForestGreen.withOpacity(0.35),
              width: 1.2,
            ),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Dynamic filled progress trail behind knob as user slides
              Obx(() {
                final currentPos = ctrl.dragPosition.value;
                final fillWidth = currentPos + knobSize + horizontalPadding;
                return Container(
                  width: fillWidth.clamp(0.0, totalWidth),
                  height: buttonHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28.r),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0FA953),
                        Color(0xFF075B30),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                );
              }),

              // Centered Prompt Label
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(left: knobSize + 8.w, right: 16.w),
                  child: Center(
                    child: Obx(() {
                      final progress = maxDrag > 0 ? (ctrl.dragPosition.value / maxDrag) : 0.0;
                      final textOpacity = (1.0 - (progress * 1.6)).clamp(0.0, 1.0);

                      return Opacity(
                        opacity: textOpacity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Slide to Book $serviceName',
                                style: TextStyle(
                                                                    fontSize: 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                '•  ₹${fare.toInt()}',
                                style: TextStyle(
                                                                    fontSize: 14.sp,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.champagneGold,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.keyboard_double_arrow_right_rounded,
                                color: Colors.white.withOpacity(0.85),
                                size: 18.sp,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              // Sliding Circular Knob
              Obx(() {
                final x = ctrl.dragPosition.value + horizontalPadding;
                return Positioned(
                  left: x,
                  child: GestureDetector(
                    key: const ValueKey('slide_knob'),
                    onTap: () {
                      ctrl.dragPosition.value = maxDrag;
                      ctrl.isCompleted.value = true;
                      onConfirm();
                      Future.delayed(const Duration(milliseconds: 520), () {
                        ctrl.reset();
                      });
                    },
                    onHorizontalDragStart: ctrl.onDragStart,
                    onHorizontalDragUpdate: (details) => ctrl.onDragUpdate(details, maxDrag),
                    onHorizontalDragEnd: (details) => ctrl.onDragEnd(details, maxDrag, onConfirm),
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.20),
                            blurRadius: 10.r,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Obx(() {
                          return Icon(
                            ctrl.isCompleted.value
                                ? Icons.check_rounded
                                : Iconsax.arrow_right_3,
                            color: AppColors.deepForestGreen,
                            size: 20.sp,
                          );
                        }),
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
