import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isFetchingLocation = false;

  // Controllers for the Location fields to update them automatically
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _longController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _salutationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _altPhoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _resourceCodeController = TextEditingController();

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showFeedback("Location services are disabled.", false);
      return;
    }

    // 2. Check permission status
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showFeedback("Location permissions are denied.", false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showFeedback("Location permissions are permanently denied. Please enable in settings.", false);
      return;
    }

    // 3. Finally, get the position
    Position position = await Geolocator.getCurrentPosition();
    _latController.text = position.latitude.toString();
    _longController.text = position.longitude.toString();
    setState(() {
      isFetchingLocation = false;
    });
  }

  final AuthService _authService = AuthService();
  void _showFeedback(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: AppColors.primary)),
        backgroundColor: isSuccess ? AppColors.secondary : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      );

      // Create the model object from controllers
      UserModel newUser = UserModel(
        username: _usernameController.text,
        password: _passwordController.text,
        firstname: _firstNameController.text,
        lastname: _lastNameController.text,
        salutation: _salutationController.text,
        email: _emailController.text,
        phoneNo: _phoneController.text,
        alternativeNo: _altPhoneController.text,
        address: _addressController.text,
        city: _cityController.text,
        state: _stateController.text,
        country: _countryController.text,
        lat: double.tryParse(_latController.text) ?? 0.0,
        longitude: double.tryParse(_longController.text) ?? 0.0,
        resourceCode: "RES001",
        userType: "USER",
      );

      bool success = await _authService.registerUser(newUser);

      Navigator.pop(context); // Remove loading dialog

      if (success) {
        _showFeedback("Welcome to the Elite Circle!", true);
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        _showFeedback("Registration failed. Please check your details.", false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.secondary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("CREATE ACCOUNT",
            style: TextStyle(color: AppColors.secondary, letterSpacing: 2, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Personal Credentials"),
              _buildField("Salutation (Mr/Ms)", Icons.person_pin),
              _buildField("First Name", Icons.person_outline),
              _buildField("Last Name", Icons.person_outline),
              _buildField("Username", Icons.alternate_email),
              _buildField("Password", Icons.lock_outline, isPass: true),

              const SizedBox(height: 30),
              _sectionTitle("Contact Information"),
              _buildField("Email", Icons.email_outlined),
              _buildField("Phone Number", Icons.phone_android),
              _buildField("Alternative Number", Icons.phone_callback),

              const SizedBox(height: 30),
              _sectionTitle("Address & Location"),
              _buildField("Address", Icons.map_outlined),
              _buildField("City", Icons.location_city),
              _buildField("State", Icons.terrain),
              _buildField("Country", Icons.public),

              const SizedBox(height: 15),
              // Location Fetcher Button
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.secondary, width: 1),
                ),
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: TextButton.icon(
                  onPressed: () => {
                    _getCurrentLocation(),
                    setState(() {
                      isFetchingLocation = true;
                    })
                  },
                  icon: const Icon(Icons.my_location, color: AppColors.secondary),
                  label: Text(isFetchingLocation ? "Fetching Location coordinates..." : "Fetch Current Coordinates",
                      style: const TextStyle(color: AppColors.secondary)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildField("Latitude", Icons.explore, controller: _latController, isDisabled: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildField("Longitude", Icons.explore, controller: _longController, isDisabled: true)),
                ],
              ),

              const SizedBox(height: 40),

              // Register Button
              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  gradient: AppGradients.goldGradient,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _handleRegister();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text("REGISTER",
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 4),
      child: Text(title.toUpperCase(),
          style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
    );
  }

  Widget _buildField(String hint, IconData icon, {bool isPass = false, TextEditingController? controller, bool isDisabled = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        enabled: !isDisabled,
        controller: controller,
        obscureText: isPass,
        style: TextStyle(color: isDisabled ? AppColors.secondary: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.4), fontSize: 14),
          prefixIcon: Icon(icon, color: AppColors.secondary, size: 20),
          filled: true,
          fillColor: AppColors.surface,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.secondary.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.secondary),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.secondary.withOpacity(0.4)),
          )
        ),
      ),
    );
  }
}