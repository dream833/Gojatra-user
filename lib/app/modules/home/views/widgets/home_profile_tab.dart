import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../../widgets/app_confirmation_dialog.dart';
import '../../../../widgets/sos_safety_sheet.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/user_terms_controller.dart';
import '../user_terms_view.dart';

/// Complete Profile & Account Tab matching GO JATRA visual specification:
/// - User profile card with "SBS", phone number, avatar "S", and "Edit profile"
/// - "Your account" section (Saved places, Payment methods, Ride preferences)
/// - "Help & safety" section (Safety centre, Help & support, Privacy & permissions)
/// - Red "Log out" button
class HomeProfileTab extends GetView<HomeController> {
  const HomeProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Page Title
          Text(
            'profile_account'.tr,
            style: TextStyle(
                            fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.4,
            ),
          ),

          SizedBox(height: 10.h),

          // 2. User Info Card (SBS, Phone, Edit Profile)
          _buildUserProfileCard(context),

          SizedBox(height: 16.h),

          // 3. "Your account" Section
          Text(
            'your_account'.tr,
            style: TextStyle(
                            fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 8.h),
          _buildYourAccountCard(context),

          SizedBox(height: 16.h),

          // 4. "Help & safety" Section
          Text(
            'help_safety'.tr,
            style: TextStyle(
                            fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 8.h),
          _buildHelpAndSafetyCard(context),

          SizedBox(height: 14.h),

          // 5. Log out row
          GestureDetector(
            onTap: () => _confirmLogout(context),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  Icon(
                    Iconsax.logout,
                    color: const Color(0xFFB3261E),
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'log_out'.tr,
                    style: TextStyle(
                                            fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB3261E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // USER PROFILE CARD
  // ===========================================================================
  Widget _buildUserProfileCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Green Avatar Circle with user photo or initial
          Obx(() {
            final photo = controller.userPhotoUrl.value.trim();
            final initial = controller.userName.value.isNotEmpty
                ? controller.userName.value[0].toUpperCase()
                : 'S';
            if (photo.isNotEmpty && photo.startsWith('http')) {
              return Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepForestGreen,
                  border: Border.all(
                    color: AppColors.deepForestGreen.withOpacity(0.25),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    photo,
                    width: 44.r,
                    height: 44.r,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
            return CircleAvatar(
              radius: 22.r,
              backgroundColor: AppColors.deepForestGreen,
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            );
          }),

          SizedBox(width: 12.w),

          // User Name & Phone Number
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      controller.userName.value,
                      style: TextStyle(
                                                fontSize: 19.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.nearBlack,
                      ),
                    )),
                SizedBox(height: 3.h),
                Obx(() {
                  final phoneText = controller.formattedUserPhone;
                  if (phoneText.isEmpty) return const SizedBox.shrink();
                  return Text(
                    phoneText,
                    style: TextStyle(
                                            fontSize: 13.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.softSlate,
                    ),
                  );
                }),
              ],
            ),
          ),

          // Edit profile link
          GestureDetector(
            onTap: () => Get.toNamed(Routes.EDIT_PROFILE),
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.edit_2,
                  size: 16.sp,
                  color: AppColors.deepForestGreen,
                ),
                SizedBox(height: 4.h),
                Text(
                  'edit_profile'.tr,
                  style: TextStyle(
                                        fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SECTION: YOUR ACCOUNT
  // ===========================================================================
  Widget _buildYourAccountCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85), width: 1.0),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Iconsax.location,
            title: 'saved_places'.tr,
            subtitle: 'saved_places_sub'.tr,
            onTap: () => Get.toNamed(Routes.SAVED_PLACES),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.card,
            title: 'payment_methods'.tr,
            subtitle: 'payment_methods_sub'.tr,
            onTap: () => Get.toNamed(Routes.PAYMENT_METHODS),
          ),
          _buildDivider(),
          _buildLanguageRow(),
          _buildDivider(),
          _buildNotificationToggleRow(),
        ],
      ),
    );
  }

  Widget _buildLanguageRow() {
    final languageService = Get.isRegistered<LanguageService>()
        ? Get.find<LanguageService>()
        : Get.put(LanguageService(), permanent: true);

    return GestureDetector(
      onTap: () => Get.toNamed(
        Routes.LANGUAGE_SELECTION,
        arguments: {'fromProfile': true},
      ),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Row(
          children: [
            Icon(Iconsax.global, color: AppColors.deepForestGreen, size: 19.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'select_language'.tr,
                    style: TextStyle(
                                            fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Obx(() {
                    final lang = languageService.selectedNativeName.value;
                    final isDefault =
                        languageService.selectedLanguageCode.value == 'en';
                    return Text(
                      isDefault ? '$lang (${'default_badge'.tr})' : lang,
                      style: TextStyle(
                                                fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                    );
                  }),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.softSlate,
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationToggleRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
      child: Row(
        children: [
          Icon(Iconsax.notification, color: AppColors.deepForestGreen, size: 19.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'notifications'.tr,
                  style: TextStyle(
                                        fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'notifications_sub'.tr,
                  style: TextStyle(
                                        fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Obx(() => Switch.adaptive(
                  value: controller.isNotificationEnabled.value,
                  activeColor: AppColors.deepForestGreen,
                  activeTrackColor: AppColors.deepForestGreen.withOpacity(0.35),
                  onChanged: (val) => controller.toggleNotifications(val),
                )),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SECTION: HELP & SAFETY
  // ===========================================================================
  Widget _buildHelpAndSafetyCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85), width: 1.0),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Iconsax.shield_tick,
            title: 'safety_centre'.tr,
            subtitle: 'safety_centre_sub'.tr,
            onTap: () => controller.showSafetySheet(),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.document_text,
            title: 'grievance'.tr,
            subtitle: 'grievance_sub'.tr,
            onTap: () => SosSafetySheet.showGrievance(),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.message_question,
            title: 'help_support'.tr,
            onTap: () => _showSupportModal(context),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.lock,
            title: 'privacy_permissions'.tr,
            onTap: () => _showPrivacyModal(context),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.document_text,
            title: 'Terms & Conditions'.tr,
            onTap: () {
              Get.lazyPut<UserTermsController>(() => UserTermsController());
              Get.to(() => const UserTermsView());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Row(
          children: [
            Icon(icon, color: AppColors.deepForestGreen, size: 19.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                                            fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 1.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                                                fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.softSlate,
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 0.8,
      indent: 45.w,
      color: AppColors.warmBeige.withOpacity(0.7),
    );
  }

  // ===========================================================================
  // MODALS & DIALOGS
  // ===========================================================================


  void _showSupportModal(BuildContext context) {
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 22.h),
          decoration: BoxDecoration(
            color: AppColors.softWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Container(
                      width: 46.r,
                      height: 46.r,
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(
                        Iconsax.headphone,
                        color: AppColors.deepForestGreen,
                        size: 22.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Help & 24x7 Support',
                            style: TextStyle(
                                                            fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Grievance & Ride Assistance Desk',
                            style: TextStyle(
                                                            fontSize: 12.sp,
                              color: AppColors.softSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _supportContactTile(
                  icon: Iconsax.call,
                  title: 'Call Grievance & Support',
                  value: '9088188440',
                  badge: '24x7',
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: '9088188440'));
                    Get.snackbar(
                      'Support Number Copied',
                      '9088188440 is ready to dial.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                ),
                SizedBox(height: 10.h),
                _supportContactTile(
                  icon: Iconsax.sms,
                  title: 'Email Customer Care',
                  value: 'care@gojatra.in',
                  badge: 'Fast Reply',
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: 'care@gojatra.in'));
                    Get.snackbar(
                      'Email Copied',
                      'care@gojatra.in copied to clipboard.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                ),
                SizedBox(height: 16.h),
                Text(
                  'Quick Help Topics',
                  style: TextStyle(
                                        fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 8.h),
                _faqItem(
                  'Lost an item during a ride?',
                  'Check your trip in Activity -> Raise a Complaint or call 9088188440 with your Ride ID.',
                ),
                SizedBox(height: 8.h),
                _faqItem(
                  'Cancellation fee or pending due?',
                  'Charges apply only if cancelled after captain waits 3+ mins at pickup. Clear dues in-app anytime.',
                ),
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForestGreen,
                    minimumSize: Size(double.infinity, 48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Close',
                    style: TextStyle(
                                            fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _supportContactTile({
    required IconData icon,
    required String title,
    required String value,
    required String badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.stone,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.warmBeige),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.deepForestGreen, size: 20.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                                            fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: TextStyle(
                                            fontSize: 14.5.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF2ED),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                badge,
                style: TextStyle(
                                    fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForestGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
                            fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            answer,
            style: TextStyle(
                            fontSize: 11.5.sp,
              height: 1.4,
              color: AppColors.softSlate,
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyModal(BuildContext context) {
    SosSafetySheet.showInfo(
      'Privacy & Permissions',
      'Review location, camera, and notification permissions.',
    );
  }

  void _confirmLogout(BuildContext context) {
    AppConfirmationDialog.showLogoutDialog(context);
  }
}
