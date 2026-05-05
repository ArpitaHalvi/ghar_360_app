import 'package:flutter/material.dart';
import 'package:ghar_360_app/utils/app_colors.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // Mock data for the subscription
  final int totalPlanDays = 365;
  final int daysRemaining = 45;

  @override
  Widget build(BuildContext context) {
    double progress = daysRemaining / totalPlanDays;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),

            // --- 1. PROFILE HEADER ---
            _buildProfileHeader(),

            const SizedBox(height: 30),

            // --- 2. SUBSCRIPTION CARD ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: _buildSubscriptionCard(progress),
            ),

            const SizedBox(height: 30),

            // --- 3. DEALER DETAILS ---
            _buildInfoSection(),

            const SizedBox(height: 20),

            // --- 4. ACTIONS ---
            _buildLogoutButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.secondary, width: 2),
          ),
          child: const CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.surface,
            child: Icon(Icons.person, size: 50, color: AppColors.secondary),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          "John Doe",
          style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const Text(
          "Senior Property Dealer",
          style: TextStyle(color: AppColors.secondary, fontSize: 14, letterSpacing: 1.2),
        ),
      ],
    );
  }

  Widget _buildSubscriptionCard(double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 5,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "ROYAL PLAN",
                style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              const Icon(Icons.verified_user, color: AppColors.secondary, size: 20),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "$daysRemaining Days Remaining",
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Custom Progress Bar
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: AppGradients.goldGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          const Text(
            "Your premium membership expires on 20 June 2026",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _infoTile(Icons.email_outlined, "Email", "john.doe@ghar360.com"),
          _infoTile(Icons.phone_outlined, "Contact", "+91 9876543210"),
          _infoTile(Icons.location_on_outlined, "Office", "Arera Colony, Bhopal, MP"),
          _infoTile(Icons.business_center_outlined, "License ID", "RES001245"),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary, size: 20),
      title: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      subtitle: Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildLogoutButton() {
    return TextButton.icon(
      onPressed: () {
        // Handle Logout Logic
      },
      icon: const Icon(Icons.logout, color: Colors.redAccent),
      label: const Text("Logout Session", style: TextStyle(color: Colors.redAccent)),
    );
  }
}