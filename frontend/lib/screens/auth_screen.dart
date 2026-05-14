import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/pipeline_provider.dart';
import '../theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController(); // Using email as username
  final _passwordController = TextEditingController();
  final _orgController = TextEditingController();
  final _roleController = TextEditingController();
  
  bool _isLogin = true;
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);
    final provider = context.read<PipelineProvider>();
    bool success = false;
    
    // Note: Backend only accepts username/password. We use email as username.
    if (_isLogin) {
      success = await provider.login(_emailController.text, _passwordController.text);
    } else {
      success = await provider.signup(_emailController.text, _passwordController.text);
      if (success) {
        if (!mounted) return;
        setState(() => _isLogin = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Signup successful! Please login."),
            backgroundColor: AppColors.success,
          )
        );
      }
    }

    if (!mounted) return;
    if (success && _isLogin) {
      Navigator.pushReplacementNamed(context, '/');
    } else if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Authentication failed."),
          backgroundColor: AppColors.error,
        )
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: () => Navigator.pushReplacementNamed(context, '/splash'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: FadeInDown(
            child: Container(
              width: 450,
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.surfaceVariant),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent1.withValues(alpha: 0.05),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(LucideIcons.shieldCheck, color: AppColors.accent2, size: 64),
                  const SizedBox(height: 24),
                  Text(
                    _isLogin ? "ENTER MISSION CONTROL" : "CREATE IDENTIFICATION", 
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Authenticate to access autonomous operations.",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  _buildTextField(_emailController, "Email Address", LucideIcons.mail, false),
                  const SizedBox(height: 16),
                  _buildTextField(_passwordController, "Password", LucideIcons.lock, true),
                  
                  if (!_isLogin) ...[
                    const SizedBox(height: 16),
                    _buildTextField(_orgController, "Organization", LucideIcons.building, false),
                    const SizedBox(height: 16),
                    _buildTextField(_roleController, "Role", LucideIcons.userCheck, false),
                  ],
                  
                  const SizedBox(height: 32),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(_isLogin ? "LOGIN" : "CREATE ACCOUNT"),
                    ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(
                      _isLogin ? "Need access? Request Account" : "Already authorized? Login", 
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool isPassword) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.accent1),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.surfaceVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent1),
        ),
      ),
    );
  }
}
