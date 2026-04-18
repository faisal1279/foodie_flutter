import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/pages/role_home.dart';

class LoginPage extends StatefulWidget {
  final bool returnToCaller;
  final String? forcedRole;

  const LoginPage({
    super.key,
    this.returnToCaller = false,
    this.forcedRole,
  });

  const LoginPage.forCheckout({super.key})
      : returnToCaller = true,
        forcedRole = 'customer';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoginMode = true;
  bool isLoading = false;
  late String selectedRole;

  static const List<Map<String, String>> _roles = [
    {
      'value': 'customer',
      'label': 'Customer',
    },
    {
      'value': 'restaurant_owner',
      'label': 'Restaurant Owner',
    },
    {
      'value': 'delivery_person',
      'label': 'Delivery Person',
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedRole = widget.forcedRole ?? 'customer';
  }

  bool _isValidEmail(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    final emailRegex = RegExp(r'^[a-z0-9._%+\-]+@[a-z0-9.\-]+\.[a-z]{2,}$');
    return emailRegex.hasMatch(normalizedEmail);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (!isLoginMode && name.isEmpty) {
      _showMessage("Please enter your name");
      return;
    }

    if (!_isValidEmail(email)) {
      _showMessage("Please enter a valid email address");
      return;
    }

    if (password.length < 4) {
      _showMessage("Password must be at least 4 characters");
      return;
    }

    setState(() {
      isLoading = true;
    });

    bool isSuccess = false;

    if (isLoginMode) {
      isSuccess = await DatabaseHelper.instance.signIn(
        email: email,
        password: password,
        role: selectedRole,
      );
    } else {
      isSuccess = await DatabaseHelper.instance.signUp(
        name: name,
        email: email,
        password: password,
        role: selectedRole,
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (!isSuccess) {
      _showMessage(
        isLoginMode
            ? "Invalid email or password."
            : "An account with this email already exists.",
      );
      return;
    }

    _completeLogin();
  }

  void _completeLogin() {
    if (widget.returnToCaller) {
      Navigator.pop(context, true);
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const RoleHomePage(),
      ),
      (route) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _deepGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 980;
            final maxContentWidth = isDesktop ? 1080.0 : 520.0;

            return Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildShowcasePanel(isDesktop: true),
                            ),
                            const SizedBox(width: 24),
                            SizedBox(
                              width: 430,
                              child: _buildFormCard(isDesktop: true),
                            ),
                          ],
                        )
                      : _buildMobileLayout(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildShowcasePanel(isDesktop: false),
        const SizedBox(height: 18),
        _buildFormCard(isDesktop: false),
      ],
    );
  }

  Widget _buildShowcasePanel({required bool isDesktop}) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 32 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff1d5f47),
            Color(0xff2f8f67),
            Color(0xff6fbea0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _primaryGreen.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -18,
            right: -12,
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -26,
            left: -16,
            child: Container(
              height: 140,
              width: 140,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 62,
                width: 62,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                isLoginMode ? "Welcome back to Foodie" : "Create your Foodie account",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isDesktop ? 36 : 30,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isLoginMode
                    ? "A cleaner campus ordering experience with customer, owner, and rider access in one app."
                    : "Join the platform and explore a polished food delivery workflow built for your project demo.",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.84),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  _FeatureBadge(
                    icon: Icons.check_circle_outline_rounded,
                    label: "Role-based access",
                  ),
                  _FeatureBadge(
                    icon: Icons.wallet_outlined,
                    label: "Wallet & checkout",
                  ),
                  _FeatureBadge(
                    icon: Icons.delivery_dining_outlined,
                    label: "Order tracking",
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Project presentation tip",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Start with the customer role, then show owner order control and rider delivery updates to present the full workflow clearly.",
                      style: TextStyle(
                        color: Color(0xffe4f4ec),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard({required bool isDesktop}) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 30 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xffe2efe6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isLoginMode ? "Sign In" : "Create Account",
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isLoginMode
                ? "Use your account details to continue."
                : "Create your account to get started.",
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff6b7280),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          _buildRoleSection(),
          const SizedBox(height: 18),
          if (!isLoginMode) ...[
            _buildInputField(
              controller: nameController,
              label: "Full Name",
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
          ],
          _buildInputField(
            controller: emailController,
            label: "Email Address",
            icon: Icons.alternate_email_rounded,
          ),
          const SizedBox(height: 14),
          _buildInputField(
            controller: passwordController,
            label: "Password",
            icon: Icons.lock_outline_rounded,
            obscureText: true,
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _deepGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                  : Text(
                      isLoginMode ? "Sign In" : "Create Account",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          if (widget.forcedRole == null || widget.forcedRole == 'customer') ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    isLoginMode = !isLoginMode;
                  });
                },
                child: Text(
                  isLoginMode
                      ? "Don't have an account? Create Account"
                      : "Already have an account? Sign In",
                  style: const TextStyle(
                    color: _primaryGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoleSection() {
    final roleOptions = widget.forcedRole == null
        ? _roles
        : _roles
            .where((role) => role['value'] == widget.forcedRole)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Role',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _deepGreen,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: roleOptions.map((role) {
            final value = role['value']!;
            final label = role['label']!;
            final isSelected = selectedRole == value;

            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: widget.forcedRole != null
                  ? null
                  : () {
                      setState(() {
                        selectedRole = value;
                      });
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _primaryGreen : const Color(0xfff9fcfa),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? _primaryGreen
                        : const Color(0xffd7e8dd),
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xff1f2937),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Color(0xff6b7280),
        ),
        prefixIcon: Icon(icon, color: _primaryGreen),
        filled: true,
        fillColor: const Color(0xfffbfdfb),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xffd7e8dd),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: _primaryGreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
