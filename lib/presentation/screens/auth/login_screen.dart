import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/utils/validator.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';

/// Offline Login Screen validating user credentials against local storage.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Clear any residual error messages on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().clearError();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final success = await auth.login(email: email, password: password);

    if (!mounted) return;

    if (success) {
      try {
        final fav = context.read<FavoriteProvider>();
        if (auth.currentUser != null) {
          await fav.loadFavorites(auth.currentUser!.id);
        }
      } catch (_) {}
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main');
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.errorMessage!,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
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
                  // Header Logo & Branding
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryTerracotta,
                            AppColors.deepNavySlate,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.local_dining_rounded,
                          size: 40,
                          color: AppColors.warmSand,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  // Heading: Selamat Datang Kembali
                  Text(
                    'Selamat Datang Kembali',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  Text(
                    'Masuk untuk mengakses resep dan koleksi kuliner tersimpan Anda.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Contextual Error Feedback Banner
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
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.paddingMd),
                  ],

                  // Email Input Field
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
                    key: const Key('login_email_field'),
                    controller: _emailController,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateEmail,
                    decoration: InputDecoration(
                      hintText: 'nama@domain.com',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                      prefixIcon: const Icon(
                        Icons.alternate_email_rounded,
                        color: AppColors.kunyitGold,
                        size: 20,
                      ),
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
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Password Input Field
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
                    key: const Key('login_password_field'),
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleLogin(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi tidak boleh kosong';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Masukkan kata sandi Anda',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                      ),
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.kunyitGold,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        key: const Key('login_toggle_password'),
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
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Submit Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('login_submit_button'),
                      onPressed: auth.isLoading ? null : _handleLogin,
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
                              'Masuk ke Nusa Food',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Guest Exploration Button
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      key: const Key('login_guest_button'),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/main');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.kunyitGold,
                        side: BorderSide(
                          color: AppColors.kunyitGold.withValues(alpha: 0.6),
                          width: 1.2,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppDimens.borderRadiusSm,
                        ),
                      ),
                      icon: const Icon(Icons.explore_outlined, size: 20, color: AppColors.kunyitGold),
                      label: Text(
                        'Jelajahi sebagai Tamu (Lihat Kuliner)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.kunyitGold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),

                  // 1-Click Demo Login
                  Center(
                    child: TextButton.icon(
                      key: const Key('login_demo_fill_button'),
                      onPressed: () async {
                        final auth = context.read<AuthProvider>();
                        try {
                          await auth.register(
                            name: 'Pencinta Kuliner',
                            email: 'demo@nusafood.id',
                            password: 'Password123',
                          );
                        } catch (_) {}
                        final success = await auth.login(
                          email: 'demo@nusafood.id',
                          password: 'Password123',
                        );
                        if (context.mounted && success) {
                          try {
                            final fav = context.read<FavoriteProvider>();
                            if (auth.currentUser != null) {
                              await fav.loadFavorites(auth.currentUser!.id);
                            }
                          } catch (_) {}
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(context, '/main');
                          }
                        }
                      },
                      icon: const Icon(Icons.flash_on_rounded, size: 16, color: AppColors.kunyitGold),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Masuk Cepat dengan Akun Demo (1-Klik)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Footer: Link to Register
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum memiliki akun?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        key: const Key('login_to_register_button'),
                        onPressed: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryTerracotta,
                          padding: const EdgeInsets.only(left: 6),
                        ),
                        child: Text(
                          'Daftar Sekarang',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTerracotta,
                          ),
                        ),
                      ),
                    ],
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingLg,
              vertical: AppDimens.paddingMd,
            ),
            child: formContent,
          ),
        ),
      ),
    );
  }
}
