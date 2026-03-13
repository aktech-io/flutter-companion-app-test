import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

const _navy = Color(0xFF1B3A5C);
const _amber = Color(0xFFE8A020);
const _skyBlue = Color(0xFF2E75B6);

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  int _currentStep = 1;
  bool _showPassword = false;
  bool _isLoading = false;
  String? _error;

  // Step 1 controllers
  final _fullNameController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();

  // Step 2 controllers
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 3
  String _otpCode = '';

  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  @override
  void dispose() {
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  int _passwordStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    return score;
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dobController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
        _error = null;
      });
    } else {
      context.go('/login');
    }
  }

  Future<void> _handleNext() async {
    setState(() => _error = null);

    if (_currentStep == 1) {
      if (!_step1Key.currentState!.validate()) return;
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (!_step2Key.currentState!.validate()) return;
      await _submitRegistration();
    } else if (_currentStep == 3) {
      await _submitOtp();
    }
  }

  Future<void> _submitRegistration() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authProvider.notifier).register(
            fullName: _fullNameController.text.trim(),
            email: _emailController.text.trim(),
            phone: '+251${_phoneController.text.trim()}',
            eaEmployeeId: _employeeIdController.text.trim(),
            password: _passwordController.text,
          );
      if (mounted) {
        setState(() {
          _currentStep = 3;
          _isLoading = false;
        });
      }
    } on ApiRequestException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.userMessage;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'An unexpected error occurred';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitOtp() async {
    if (_otpCode.length < 6) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authProvider.notifier).verifyPhone(_otpCode);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Account created successfully! Please sign in.',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/login');
      }
    } on ApiRequestException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.userMessage;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'An unexpected error occurred';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Progress bar
            _buildProgressBar(),
            // Step label
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Step $_currentStep of 3 \u2014 ${_stepTitle()}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Step content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.1, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _buildStepContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stepTitle() {
    switch (_currentStep) {
      case 1:
        return 'Personal Details';
      case 2:
        return 'Phone & Password';
      case 3:
        return 'OTP Verification';
      default:
        return '';
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 16, top: 4, bottom: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back, size: 22, color: _navy),
          ),
          const SizedBox(width: 4),
          Text(
            'Create Account',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            children: List.generate(3, (i) {
              final stepNum = i + 1;
              final isActive = stepNum <= _currentStep;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? _amber : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          // Step number indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(3, (i) {
              final stepNum = i + 1;
              final isActive = stepNum <= _currentStep;
              final isCurrent = stepNum == _currentStep;
              return Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? _amber
                      : isActive
                          ? _amber.withValues(alpha: 0.3)
                          : AppColors.border,
                ),
                child: Center(
                  child: Text(
                    '${stepNum}',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isCurrent
                          ? Colors.white
                          : isActive
                              ? _amber
                              : AppColors.mutedForeground,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 1:
        return _buildStep1(key: const ValueKey('step1'));
      case 2:
        return _buildStep2(key: const ValueKey('step2'));
      case 3:
        return _buildStep3(key: const ValueKey('step3'));
      default:
        return const SizedBox.shrink();
    }
  }

  // Step 1: Personal Details
  Widget _buildStep1({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step1Key,
        child: Column(
          children: [
            if (_error != null) ...[
              _buildErrorBanner(),
              const SizedBox(height: 16),
            ],
            _buildInputField(
              controller: _fullNameController,
              icon: Icons.person_outline,
              hint: 'Full Name',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
            ),
            const SizedBox(height: 14),
            _buildInputField(
              controller: _employeeIdController,
              icon: Icons.badge_outlined,
              hint: 'EA Employee / Pilot ID',
              hintBelow: 'e.g. ET-1234',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Employee ID is required' : null,
            ),
            const SizedBox(height: 14),
            _buildInputField(
              controller: _emailController,
              icon: Icons.mail_outline,
              hint: 'Email Address',
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            _buildInputField(
              controller: _dobController,
              icon: Icons.calendar_today,
              hint: 'Date of Birth (optional)',
              readOnly: true,
              onTap: _pickDateOfBirth,
              suffixIcon: Icons.calendar_today,
            ),
            const SizedBox(height: 32),
            _buildBottomButtons(buttonLabel: 'Continue'),
            const SizedBox(height: 12),
            Text(
              'Your details are verified against EA records.',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Step 2: Phone & Password
  Widget _buildStep2({Key? key}) {
    final strength = _passwordStrength(_passwordController.text);

    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step2Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error != null) ...[
              _buildErrorBanner(),
              const SizedBox(height: 16),
            ],

            // Phone field with +251 prefix
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.inter(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Phone Number',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.mutedForeground.withValues(alpha: 0.6),
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('\u{1F1EA}\u{1F1F9}',
                          style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _navy.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '+251',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.border, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.border, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _skyBlue, width: 1.5),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Phone is required';
                if (v.trim().length < 9) return 'Enter a valid phone number';
                return null;
              },
            ),
            const SizedBox(height: 4),
            Text(
              'This must match your Telebirr account',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 14),

            // Password field
            TextFormField(
              controller: _passwordController,
              obscureText: !_showPassword,
              style: GoogleFonts.inter(fontSize: 14),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Password',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.mutedForeground.withValues(alpha: 0.6),
                ),
                prefixIcon: const Icon(Icons.lock_outline,
                    size: 18, color: _skyBlue),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                    color: AppColors.mutedForeground,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.border, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.border, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _skyBlue, width: 1.5),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 8) {
                  return 'Password must be at least 8 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),

            // Password strength indicator
            Row(
              children: List.generate(4, (i) {
                final isActive = i < strength;
                Color barColor;
                if (!isActive) {
                  barColor = AppColors.border;
                } else if (strength <= 1) {
                  barColor = AppColors.destructive;
                } else if (strength <= 2) {
                  barColor = AppColors.warning;
                } else if (strength == 3) {
                  barColor = _amber;
                } else {
                  barColor = AppColors.success;
                }
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                    height: 4,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),

            // Confirm password
            _buildInputField(
              controller: _confirmPasswordController,
              icon: Icons.lock_outline,
              hint: 'Confirm Password',
              obscureText: true,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Please confirm your password';
                }
                if (v != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Info box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _skyBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.smartphone, size: 20, color: _skyBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "We'll send a 6-digit OTP to your phone number to verify your identity.",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _buildBottomButtons(buttonLabel: 'Continue'),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Step 3: OTP Verification
  Widget _buildStep3({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Phone icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _skyBlue.withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.smartphone, size: 32, color: _skyBlue),
          ),
          const SizedBox(height: 16),
          Text(
            'Verify Your Number',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter the 6-digit code sent to\n+251 ${_phoneController.text.replaceRange(
                  _phoneController.text.length > 3 ? 2 : _phoneController.text.length,
                  _phoneController.text.length > 6 ? _phoneController.text.length - 4 : _phoneController.text.length,
                  ' XXX ',
                )}',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.mutedForeground,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          if (_error != null) ...[
            _buildErrorBanner(),
            const SizedBox(height: 16),
          ],

          // OTP fields
          PinCodeTextField(
            appContext: context,
            length: 6,
            onChanged: (value) => setState(() => _otpCode = value),
            onCompleted: (_) => _submitOtp(),
            keyboardType: TextInputType.number,
            animationType: AnimationType.fade,
            textStyle: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(12),
              fieldHeight: 56,
              fieldWidth: 48,
              activeFillColor: AppColors.card,
              inactiveFillColor: AppColors.card,
              selectedFillColor: AppColors.card,
              activeColor: _amber,
              inactiveColor: AppColors.border,
              selectedColor: _amber,
              borderWidth: 2,
            ),
            enableActiveFill: true,
          ),
          const SizedBox(height: 12),

          Text(
            'Resend in 0:45',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 32),

          _buildBottomButtons(buttonLabel: 'Verify & Continue'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    String? hintBelow,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          style: GoogleFonts.inter(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.mutedForeground.withValues(alpha: 0.6),
            ),
            prefixIcon: Icon(icon, size: 18, color: _skyBlue),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, size: 18, color: AppColors.mutedForeground)
                : null,
            filled: true,
            fillColor: AppColors.card,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _skyBlue, width: 1.5),
            ),
          ),
          validator: validator,
        ),
        if (hintBelow != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              hintBelow,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.mutedForeground,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.destructive.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline,
              size: 18, color: AppColors.destructive),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.destructive,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons({required String buttonLabel}) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: _amber,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _amber.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: _amber.withValues(alpha: 0.35),
          textStyle: GoogleFonts.montserrat(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(buttonLabel),
      ),
    );
  }
}
