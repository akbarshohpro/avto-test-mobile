import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_providers.dart';
import 'package:avtotest/core/constants/app_colors.dart';
import 'package:avtotest/core/widgets/app_snackbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pinput/pinput.dart';
import 'dart:async';

class VerifyOtpPage extends ConsumerStatefulWidget {
  final String email;
  final bool isRecovery;
  const VerifyOtpPage({
    super.key,
    required this.email,
    this.isRecovery = false,
  });

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  final _pinController = TextEditingController();
  bool _isLoading = false;

  // Timer related
  Timer? _timer;
  int _start = 120;
  bool _canResend = false;

  void startTimer() {
    _canResend = false;
    _start = 120;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          _canResend = true;
          timer.cancel();
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verifyOtp(String code) async {
    if (code.length != 6) return;

    setState(() => _isLoading = true);

    final Map<String, dynamic> result;
    if (widget.isRecovery) {
      result = await ref
          .read(authProvider.notifier)
          .verifyResetOtp(email: widget.email, token: code);
    } else {
      result = await ref
          .read(authProvider.notifier)
          .verifyLoginOtp(email: widget.email, token: code);
    }

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        if (widget.isRecovery) {
          context.go('/reset-password');
        } else {
          context.go('/');
        }
      } else {
        _pinController.clear();
        AppSnackBar.show(
          context,
          result['error'] ?? 'auth.otp_invalid_code'.tr(),
          type: SnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 24,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 10,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('auth.otp_verify_title'.tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_outlined,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'auth.otp_verify_desc'.tr().replaceFirst('{email}', widget.email),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 48),
            Pinput(
              length: 6,
              controller: _pinController,
              defaultPinTheme: defaultPinTheme,
              focusedPinTheme: focusedPinTheme,
              separatorBuilder: (index) => const SizedBox(width: 8),
              hapticFeedbackType: HapticFeedbackType.lightImpact,
              onCompleted: _verifyOtp,
              cursor: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    width: 22,
                    height: 1,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () => _verifyOtp(_pinController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'auth.otp_verify_button'.tr(),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 24),

            // Timer and Resend
            if (!_canResend)
              Text(
                'Kodni qayta yuborish: ${_start ~/ 60}:${(_start % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              )
            else
              TextButton(
                onPressed: () {
                  ref.read(authProvider.notifier).sendOtpCode(widget.email);
                  startTimer();
                },
                child: Text(
                  'Qayta yuborish',
                  style: TextStyle(
                    color: AppColors.primary.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  }
}
