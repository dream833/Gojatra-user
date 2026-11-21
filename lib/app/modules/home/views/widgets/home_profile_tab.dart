import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../data/config/appcolor.dart';
import '../../../../routes/app_pages.dart';
import '../../../../widgets/app_confirmation_dialog.dart';
import '../../controllers/home_controller.dart';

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
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Page Title
          Text(
            'Profile & account',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.4,
            ),
          ),

          SizedBox(height: 16.h),

          // 2. User Info Card (SBS, Phone, Edit Profile)
          _buildUserProfileCard(context),

          SizedBox(height: 24.h),

          // 3. "Your account" Section
          Text(
            'Your account',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 12.h),
          _buildYourAccountCard(context),

          SizedBox(height: 24.h),

          // 4. "Help & safety" Section
          Text(
            'Help & safety',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 12.h),
          _buildHelpAndSafetyCard(context),

          SizedBox(height: 24.h),

          // 5. Log out row
          GestureDetector(
            onTap: () => _confirmLogout(context),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  Icon(
                    Iconsax.logout,
                    color: const Color(0xFFB3261E),
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Log out',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Green Avatar Circle with initial "S"
          CircleAvatar(
            radius: 28.r,
            backgroundColor: AppColors.deepForestGreen,
            child: Obx(() {
              final initial = controller.userName.value.isNotEmpty
                  ? controller.userName.value[0].toUpperCase()
                  : 'S';
              return Text(
                initial,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              );
            }),
          ),

          SizedBox(width: 14.w),

          // User Name & Phone Number
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      controller.userName.value,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.nearBlack,
                      ),
                    )),
                SizedBox(height: 3.h),
                Text(
                  '+91 98765 43210',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),

          // Edit profile link
          GestureDetector(
            onTap: () => _showEditProfileModal(context),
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
                  'Edit profile',
                  style: TextStyle(
                    fontFamily: 'Manrope',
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
            title: 'Saved places',
            subtitle: 'Home, Work & more',
            onTap: () => _showSavedPlacesModal(context),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.card,
            title: 'Payment methods',
            subtitle: 'Add card or UPI',
            onTap: () => _showPaymentsModal(context),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.setting_4,
            title: 'Ride preferences',
            subtitle: 'Accessibility & communication',
            onTap: () => _showPreferencesModal(context),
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
            title: 'Safety centre',
            onTap: () => controller.showSafetySheet(),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.message_question,
            title: 'Help & support',
            onTap: () => _showSupportModal(context),
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Iconsax.lock,
            title: 'Privacy & permissions',
            onTap: () => _showPrivacyModal(context),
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, color: AppColors.deepForestGreen, size: 22.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.sp,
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
              size: 20.sp,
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
      indent: 52.w,
      color: AppColors.warmBeige.withOpacity(0.7),
    );
  }

  // ===========================================================================
  // MODALS & DIALOGS
  // ===========================================================================
  void _showEditProfileModal(BuildContext context) {
    final nameCtrl = TextEditingController(text: controller.userName.value);
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit Profile',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: nameCtrl,
              autofocus: true,
              style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, color: AppColors.nearBlack),
              decoration: InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 2),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  controller.userName.value = nameCtrl.text.trim();
                  Get.back();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
              ),
              child: const Text('Save Changes', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showSavedPlacesModal(BuildContext context) {
    _showSimpleInfoModal('Saved Places', 'Manage your frequent pickup and dropoff destinations like Home and Work.');
  }

  void _showPaymentsModal(BuildContext context) {
    _showSimpleInfoModal('Payment Methods', 'Manage UPI accounts, credit/debit cards, and GoPay Wallet balance.');
  }

  void _showPreferencesModal(BuildContext context) {
    _showSimpleInfoModal('Ride Preferences', 'Set temperature, quiet ride, and captain accessibility preferences.');
  }

  void _showSupportModal(BuildContext context) {
    _showSimpleInfoModal('Help & Support', 'Reach out to 24x7 customer assistance or browse ride FAQs.');
  }

  void _showPrivacyModal(BuildContext context) {
    _showSimpleInfoModal('Privacy & Permissions', 'Review location, camera, and notification permissions.');
  }

  void _showSimpleInfoModal(String title, String description) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontFamily: 'Manrope', fontSize: 18.sp, fontWeight: FontWeight.w800, color: AppColors.nearBlack)),
            SizedBox(height: 10.h),
            Text(description, style: TextStyle(fontFamily: 'Manrope', fontSize: 13.5.sp, color: AppColors.softSlate, height: 1.4)),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
              ),
              child: const Text('Close', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    AppConfirmationDialog.showLogoutDialog(context);
  }
}
