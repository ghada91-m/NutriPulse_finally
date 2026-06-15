import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/routes_name.dart';
import '../../../core/validators/app_validator.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  bool isChecked = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  // controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // optional health fields
  int? selectedGender;  // 0=Male, 1=Female
  int? selectedGoal;    // 0=WeightLoss, 1=Maintenance, 2=WeightGain

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!isChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the Terms of Service.')),
      );
      return;
    }
    try {
      await _authService.register(
        userName: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        age: int.tryParse(ageController.text) ?? 0,
        gender: selectedGender,
        weightKg: double.tryParse(weightController.text),
        heightCm: double.tryParse(heightController.text),
        goal: selectedGoal,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully!')),
      );
      Navigator.pushReplacementNamed(context, RoutesName.collectData);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            height: 240,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withValues(alpha: 0.12),
                  AppColors.background,
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // ── Header ──────────────────────────────────────────────
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        const Text(
                          'NutriPulse',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            fontSize: 18,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(width: 40),
                      ],
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Start your wellness journey with smart health tracking.',
                      style: TextStyle(color: AppColors.textLight, fontSize: 15),
                    ),
                    const SizedBox(height: 34),

                    // ── Full Name ────────────────────────────────────────────
                    _label('FULL NAME'),
                    AppTextField(
                      controller: nameController,
                      hint: 'John Doe',
                      icon: Icons.person_outline,
                      validator: AppValidator.validateName,
                    ),
                    const SizedBox(height: 22),

                    // ── Email ────────────────────────────────────────────────
                    _label('EMAIL ADDRESS'),
                    AppTextField(
                      controller: emailController,
                      hint: 'example@email.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: AppValidator.validateEmail,
                    ),
                    const SizedBox(height: 22),

                    // ── Age ──────────────────────────────────────────────────
                    _label('AGE'),
                    AppTextField(
                      controller: ageController,
                      hint: '25',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Age is required';
                        final n = int.tryParse(v);
                        if (n == null || n < 1 || n > 120) return 'Enter a valid age';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // ── Health Profile (optional) ────────────────────────────
                    _sectionDivider('HEALTH PROFILE — OPTIONAL'),
                    const SizedBox(height: 4),
                    const Text(
                      'Providing your health details lets us auto-assign the best dietary plan for you.',
                      style: TextStyle(color: AppColors.textLight, fontSize: 12),
                    ),
                    const SizedBox(height: 16),

                    _label('GENDER'),
                    _DropdownField(
                      value: selectedGender,
                      hint: 'Select gender',
                      icon: Icons.wc_outlined,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Male')),
                        DropdownMenuItem(value: 1, child: Text('Female')),
                      ],
                      onChanged: (v) => setState(() => selectedGender = v),
                    ),
                    const SizedBox(height: 22),

                    _label('WEIGHT (KG)'),
                    AppTextField(
                      controller: weightController,
                      hint: '70.0',
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 22),

                    _label('HEIGHT (CM)'),
                    AppTextField(
                      controller: heightController,
                      hint: '175',
                      icon: Icons.height_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 22),

                    _label('GOAL'),
                    _DropdownField(
                      value: selectedGoal,
                      hint: 'Select goal',
                      icon: Icons.flag_outlined,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Weight Loss')),
                        DropdownMenuItem(value: 1, child: Text('Maintenance')),
                        DropdownMenuItem(value: 2, child: Text('Weight Gain')),
                      ],
                      onChanged: (v) => setState(() => selectedGoal = v),
                    ),
                    const SizedBox(height: 28),

                    // ── Password ─────────────────────────────────────────────
                    _label('PASSWORD'),
                    AppTextField(
                      controller: passwordController,
                      hint: 'Enter password',
                      icon: Icons.lock_outline,
                      obscureText: obscurePassword,
                      validator: AppValidator.validatePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: AppColors.textLight,
                        ),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 22),

                    _label('CONFIRM PASSWORD'),
                    AppTextField(
                      controller: confirmPasswordController,
                      hint: 'Confirm password',
                      icon: Icons.lock_outline,
                      obscureText: obscureConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                          color: AppColors.textLight,
                        ),
                        onPressed: () =>
                            setState(() => obscureConfirmPassword = !obscureConfirmPassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Confirm your password';
                        if (value != passwordController.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // ── Terms checkbox ───────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            activeColor: AppColors.primary,
                            value: isChecked,
                            onChanged: (v) => setState(() => isChecked = v!),
                          ),
                          const Expanded(
                            child: Text(
                              'I agree to the Terms of Service and Privacy Policy',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Submit ───────────────────────────────────────────────
                    AppButton(text: 'Create Account', onPressed: _submit),
                    const SizedBox(height: 28),

                    // ── Login link ───────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account? '),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacementNamed(
                              context, RoutesName.login),
                          child: const Text(
                            'Log in',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textLight,
          ),
        ),
      );

  Widget _sectionDivider(String text) => Row(
        children: [
          Expanded(child: Divider(color: AppColors.border, thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textLight,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.border, thickness: 1)),
        ],
      );
}

// ── Dropdown ─────────────────────────────────────────────────────────────────

class _DropdownField extends StatelessWidget {
  final int? value;
  final String hint;
  final IconData icon;
  final List<DropdownMenuItem<int>> items;
  final ValueChanged<int?> onChanged;

  const _DropdownField({
    required this.value,
    required this.hint,
    required this.icon,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        hint: Text(hint, style: const TextStyle(color: AppColors.textLight)),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.primary),
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.20),
              width: 1.5,
            ),
          ),
        ),
        items: items,
        onChanged: onChanged,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
