import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ghar_360_app/providers/user_provider.dart';
import 'package:ghar_360_app/screens/auth/login_screen.dart';
import 'package:ghar_360_app/services/auth_service.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../widgets/initials_avatar.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userData = userProvider.userData;

    if (userData == null) {
      return const Scaffold(
        backgroundColor: AppColors.black,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      );
    }

    final displayName =
        '${userData['salutation'] ?? ''} ${userData['firstname'] ?? ''} ${userData['lastname'] ?? ''}'
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

    return Scaffold(
      backgroundColor: AppColors.black,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(displayName),
                const SizedBox(height: 30),
                _buildProfileHeader(userData, displayName),
                const SizedBox(height: 30),
                _buildInfoSection(userData),
                const SizedBox(height: 24),
                _buildLogoutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String displayName) {
    return Row(
      children: [
        Image.asset(
          "assets/images/logos/png/app-logo-1.png",
          width: 26,
          height: 26,
          errorBuilder:
              (context, error, stackTrace) => const Icon(
                Icons.home_rounded,
                color: AppColors.secondary,
                size: 20,
              ),
        ),
        const SizedBox(width: 8),
        const Text(
          "GHAR360",
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        const Spacer(),
        InitialsAvatar(
          displayName: displayName.isEmpty ? "Guest" : displayName,
        ),
      ],
    );
  }

  Widget _buildProfileHeader(Map<dynamic, dynamic> data, String displayName) {
    final userType = data['userType']?.toString().trim();
    final role =
        (userType != null && userType.isNotEmpty)
            ? userType.toUpperCase()
            : "PROPERTY DEALER";

    return Center(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.secondary, width: 2),
                ),
                child: const CircleAvatar(
                  radius: 55,
                  backgroundColor: AppColors.surface,
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondary,
                  ),
                  child: const Icon(
                    Icons.verified,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            displayName.isEmpty ? "Guest" : displayName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            role,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(Map<dynamic, dynamic> data) {
    final office = [
      data['city'],
      data['state'],
      data['country'],
    ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _infoTile(Icons.email_outlined, "Email", data['email']),
          _divider(),
          _infoTile(Icons.phone_outlined, "Contact", data['phoneNo']),
          _divider(),
          _infoTile(
            Icons.location_on_outlined,
            "Office",
            office.isEmpty ? null : office,
          ),
          _divider(),
          _infoTile(
            Icons.business_center_outlined,
            "Alternate Number",
            data['alternativeNo'],
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
    height: 1,
    color: AppColors.secondary.withOpacity(0.08),
    indent: 16,
    endIndent: 16,
  );

  Widget _infoTile(IconData icon, String label, dynamic value) {
    final displayValue =
        (value == null || value.toString().trim().isEmpty)
            ? "N/A"
            : value.toString();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.secondary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
      ),
      child: TextButton.icon(
        onPressed: () async {
          // 1. Show a loading indicator (optional but recommended)
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
          );

          final authService = AuthService();
          final userProvider = context.read<UserProvider>();
          final String? token = userProvider.userData?['accessToken'];

          // Best-effort: tell the server to invalidate the session, but don't
          // let a slow/failed API call block clearing local data below.
          if (token != null) {
            try {
              await authService.logoutUser(token);
            } catch (_) {
              // Ignored: local logout must proceed regardless of network/API errors.
            }
          }

          await userProvider.logout();

          if (mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Logged out successfully!")),
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );
          }
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        icon: const Icon(Icons.logout, color: Colors.redAccent),
        label: const Text(
          "Logout Session",
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
