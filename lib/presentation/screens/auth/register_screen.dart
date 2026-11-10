import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/utils/validator.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';

/// Offline Registration Screen with strict duplicate email enforcement.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().clearError();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final success = await auth.register(
      name: name,
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (success) {
      try {
        final fav = context.read<FavoriteProvider>();
        if (auth.currentUser != null) {
          await fav.loadFavorites(auth.currentUser!.id);
        }
      } catch (_) {}
      if (!mounted) return;
      // Auto-login upon registration: navigate directly to main dashboard
      Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.errorMessage!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimens.borderRadiusSm,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDesktop = ResponsiveUtils.isDesktop(context);

    Widget formContent = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
                  // Offline badge
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.kunyitGold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.kunyitGold.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        'AKUN OFFLINE LOKAL',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: AppColors.kunyitGold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  // Heading
                  Text(
                    'Buat Akun Penjelajah',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Simpan riwayat dan tandai resep kuliner favorit langsung di perangkat Anda.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Dynamic Error Feedback Banner
                  if (auth.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppDimens.paddingSm + 4),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withValues(alpha: 0.12),
                        borderRadius: AppDimens.borderRadiusSm,
                        border: Border.all(
                          color: AppColors.errorRed.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.errorRed,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.paddingMd),
                  ],

                  // Field 1: Nama Lengkap
                  Text(
                    'Nama Lengkap',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_name_field'),
                    controller: _nameController,
                    focusNode: _nameFocus,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateName,
                    decoration: _buildInputDecoration(
                      hint: 'Contoh: Budi Santoso',
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 2: Alamat Email
                  Text(
                    'Alamat Email',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_email_field'),
                    controller: _emailController,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateEmail,
                    decoration: _buildInputDecoration(
                      hint: 'nama@domain.com',
                      icon: Icons.alternate_email_rounded,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 3: Kata Sandi
                  Text(
                    'Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_password_field'),
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validatePassword,
                    decoration: _buildInputDecoration(
                      hint: 'Min. 6 karakter huruf & angka',
                      icon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        key: const Key('register_toggle_password'),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 4: Konfirmasi Kata Sandi
                  Text(
                    'Konfirmasi Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_confirm_password_field'),
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocus,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleRegister(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: (val) => Validator.validateConfirmPassword(
                      _passwordController.text,
                      val,
                    ),
                    decoration: _buildInputDecoration(
                      hint: 'Ulangi kata sandi Anda',
                      icon: Icons.lock_reset_rounded,
                      suffixIcon: IconButton(
                        key: const Key('register_toggle_confirm_password'),
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Submit Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('register_submit_button'),
                      onPressed: auth.isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        disabledBackgroundColor:
                            AppColors.primaryTerracotta.withValues(alpha: 0.6),
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDimens.borderRadiusSm,
                        ),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Daftar Akun Baru',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Footer: Link to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah memiliki akun?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        key: const Key('register_to_login_button'),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryTerracotta,
                          padding: const EdgeInsets.only(left: 6),
                        ),
                        child: Text(
                          'Masuk',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTerracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.paddingSm),

                  // Guest Exploration Link
                  Center(
                    child: TextButton.icon(
                      key: const Key('register_guest_button'),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/main');
                      },
                      icon: const Icon(Icons.explore_outlined, size: 16, color: AppColors.kunyitGold),
                      label: Text(
                        'Lewati & Jelajahi sebagai Tamu',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.kunyitGold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );

    if (isDesktop) {
      formContent = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxFormWidth),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.cardObsidian,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: formContent,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.warmSand,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingLg,
              vertical: AppDimens.paddingSm,
            ),
            child: formContent,
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        color: AppColors.textSecondary.withValues(alpha: 0.6),
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.kunyitGold,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.cardObsidian,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: AppDimens.borderRadiusSm,
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppDimens.borderRadiusSm,
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppDimens.borderRadiusSm,
        borderSide: BorderSide(
          color: AppColors.primaryTerracotta,
          width: 1.5,
        ),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: AppDimens.borderRadiusSm,
        borderSide: BorderSide(
          color: AppColors.errorRed,
        ),
      ),
    );
  }
}
