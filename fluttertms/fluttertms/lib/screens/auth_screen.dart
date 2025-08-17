import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:animate_do/animate_do.dart';
import 'package:tender_management/screens/admin.dart';
import 'package:tender_management/screens/user.dart';
import '../providers/auth_provider.dart';


/// 🔹 Background wrapper for full-screen background image + animated overlay
class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  const BackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.network(
            'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?ixlib=rb-1.2.1&auto=format&fit=crop&w=1350&q=80',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.black.withOpacity(0.3),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final registerNameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();
  String selectedRole = '';

  final List<String> roles = ['admin', 'user', 'employee', 'audit'];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Determine layout width
    final cardWidth = screenWidth > 900
        ? 600.0
        : screenWidth > 600
            ? 450.0
            : double.infinity;

    return Scaffold(
      body: BackgroundWrapper(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Card(
                color: Colors.white.withOpacity(0.95),
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: cardWidth,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElasticIn(
                        child: Icon(Icons.gavel,
                            size: 72, color: Colors.teal.shade400),
                      ),
                      const SizedBox(height: 16),
                      FadeIn(
                        duration: const Duration(milliseconds: 800),
                        child: Text(
                          "Tender Management System",
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Colors.teal.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ToggleButtons(
                        isSelected: [isLogin, !isLogin],
                        onPressed: (index) {
                          setState(() => isLogin = index == 0);
                        },
                        borderRadius: BorderRadius.circular(12),
                        selectedColor: Colors.white,
                        fillColor: Colors.teal,
                        splashColor: Colors.tealAccent,
                        children: const [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text("Login"),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text("Register"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder: (child, anim) =>
                            FadeTransition(opacity: anim, child: child),
                        child: isLogin
                            ? _buildLoginForm(authProvider)
                            : _buildRegisterForm(authProvider),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 Login Form
  Widget _buildLoginForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey("loginForm"),
      children: [
        _customInput(
          controller: loginEmailController,
          label: "Email",
          icon: Icons.email,
        ),
        const SizedBox(height: 16),
        _customInput(
          controller: loginPasswordController,
          label: "Password",
          icon: Icons.lock,
          isPassword: true,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.login),
            onPressed: () async {
              await authProvider.login(
                loginEmailController.text.trim(),
                loginPasswordController.text.trim(),
              );
              if (authProvider.user != null) {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.success,
                  animType: AnimType.bottomSlide,
                  title: "Login Successful",
                  desc: "Welcome, ${authProvider.user!.username}",
                ).show();

                // 🔹 Role-based navigation
                if (authProvider.user!.role == 'admin') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminDashboard()),
                  );
                } else if (authProvider.user!.role == 'user') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const UserDashboard()),
                  );
                } else {
                  // For other roles or fallback
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.info,
                    animType: AnimType.bottomSlide,
                    title: "Notice",
                    desc: "Logged in, but role has no dashboard.",
                  ).show();
                }
              } else {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.error,
                  animType: AnimType.bottomSlide,
                  title: "Login Failed",
                  desc: "Invalid email or password.",
                ).show();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            label: authProvider.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    "Login",
                    style: TextStyle(fontSize: 16),
                  ),
          ),
        ),
      ],
    );
  }

  /// 🔹 Register Form
  Widget _buildRegisterForm(AuthProvider authProvider) {
    return Column(
      key: const ValueKey("registerForm"),
      children: [
        _customInput(
          controller: registerNameController,
          label: "Full Name",
          icon: Icons.person,
        ),
        const SizedBox(height: 16),
        _customInput(
          controller: registerEmailController,
          label: "Email",
          icon: Icons.email,
        ),
        const SizedBox(height: 16),
        _customInput(
          controller: registerPasswordController,
          label: "Password",
          icon: Icons.lock,
          isPassword: true,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: selectedRole.isNotEmpty ? selectedRole : null,
          items: roles.map((role) {
            return DropdownMenuItem(value: role, child: Text(role));
          }).toList(),
          onChanged: (value) => setState(() => selectedRole = value ?? ''),
          decoration: InputDecoration(
            labelText: "Role",
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.app_registration),
            onPressed: () async {
              bool success = await authProvider.register(
                registerNameController.text.trim(),
                registerEmailController.text.trim(),
                registerPasswordController.text.trim(),
                selectedRole,
              );
              if (success) {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.success,
                  animType: AnimType.bottomSlide,
                  title: "Registration Successful",
                  desc: "You can now log in.",
                ).show();
                setState(() => isLogin = true);
              } else {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.error,
                  animType: AnimType.bottomSlide,
                  title: "Registration Failed",
                  desc: "Please try again.",
                ).show();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade700,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            label: const Text(
              "Register",
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  /// 🔹 Custom Text Input with animation
  Widget _customInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.teal),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white.withOpacity(0.9),
        ),
      ),
    );
  }
}
