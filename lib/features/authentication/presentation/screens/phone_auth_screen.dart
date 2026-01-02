import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/snackbar_service.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';

/// Phone authentication screen with OTP
class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isLoading = false;
  bool _otpSent = false;
  String? _verificationId;
  int _resendTimer = 0;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() => _resendTimer = 60);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() => _resendTimer--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final phoneNumber = '+91${_phoneController.text.trim()}'; // India code, adjust as needed

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android)
          debugPrint('📱 Phone auto-verified');
          setState(() => _isLoading = true);
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            if (mounted) {
              SnackBarService.showSuccess('Signed in successfully!');
              context.pushReplacement('/');
            }
          } catch (e) {
            debugPrint('❌ Auto sign-in failed: $e');
            SnackBarService.showError('Auto sign-in failed');
          } finally {
            if (mounted) setState(() => _isLoading = false);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Phone verification failed: ${e.message}');
          setState(() => _isLoading = false);
          SnackBarService.showError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('✉️ OTP sent to $phoneNumber');
          setState(() {
            _otpSent = true;
            _verificationId = verificationId;
            _isLoading = false;
          });
          _startResendTimer();
          SnackBarService.showSuccess('OTP sent successfully!');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('⏰ Code auto-retrieval timeout');
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('❌ Send OTP error: $e');
      setState(() => _isLoading = false);
      SnackBarService.showError('Failed to send OTP');
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().length != 6) {
      SnackBarService.showError('Please enter a 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create phone auth credential
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );

      // Sign in with credential
      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        debugPrint('✅ Phone auth successful');
        SnackBarService.showSuccess('Signed in successfully!');
        context.pushReplacement('/');
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ OTP verification failed: ${e.message}');
      if (e.code == 'invalid-verification-code') {
        SnackBarService.showError('Invalid OTP. Please try again.');
      } else {
        SnackBarService.showError(e.message ?? 'Verification failed');
      }
    } catch (e) {
      debugPrint('❌ Verification error: $e');
      SnackBarService.showError('Verification failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOTP() async {
    if (_resendTimer > 0) return;

    setState(() => _isLoading = true);

    final phoneNumber = '+91${_phoneController.text.trim()}';

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('📱 Phone auto-verified on resend');
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (mounted) {
            SnackBarService.showSuccess('Signed in successfully!');
            context.pushReplacement('/');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Resend failed: ${e.message}');
          setState(() => _isLoading = false);
          SnackBarService.showError(e.message ?? 'Failed to resend OTP');
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('✉️ OTP resent to $phoneNumber');
          setState(() {
            _verificationId = verificationId;
            _isLoading = false;
          });
          _startResendTimer();
          SnackBarService.showSuccess('OTP resent successfully!');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('❌ Resend OTP error: $e');
      setState(() => _isLoading = false);
      SnackBarService.showError('Failed to resend OTP');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Phone Sign In')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Icon
                    Icon(Icons.phone_android, size: 64, color: theme.colorScheme.primary),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      _otpSent ? 'Verify OTP' : 'Enter Phone Number',
                      style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      _otpSent
                          ? 'Enter the 6-digit code sent to\n+91 ${_phoneController.text}'
                          : 'We\'ll send you a verification code',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    if (!_otpSent) ...[
                      // Phone number input
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        enabled: !_isLoading,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '9876543210',
                          prefixIcon: const Icon(Icons.phone),
                          prefixText: '+91 ',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (value.length != 10) {
                            return 'Please enter a valid 10-digit number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Send OTP button
                      PrimaryButton(
                        text: 'Send OTP',
                        onPressed: _isLoading ? null : _sendOTP,
                        isLoading: _isLoading,
                      ),
                    ] else ...[
                      // OTP input
                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        enabled: !_isLoading,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8),
                        decoration: InputDecoration(
                          labelText: 'OTP Code',
                          hintText: '000000',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Verify button
                      PrimaryButton(
                        text: 'Verify OTP',
                        onPressed: _isLoading ? null : _verifyOTP,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 16),

                      // Resend OTP
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Didn\'t receive OTP?', style: theme.textTheme.bodyMedium),
                          TextButton(
                            onPressed: _resendTimer > 0 || _isLoading ? null : _resendOTP,
                            child: Text(_resendTimer > 0 ? 'Resend in ${_resendTimer}s' : 'Resend'),
                          ),
                        ],
                      ),

                      // Change number
                      TextButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() {
                                  _otpSent = false;
                                  _otpController.clear();
                                  _timer?.cancel();
                                  _resendTimer = 0;
                                });
                              },
                        icon: const Icon(Icons.edit),
                        label: const Text('Change Phone Number'),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Back to login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Or sign in with', style: theme.textTheme.bodyMedium),
                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  context.pop();
                                },
                          child: const Text('Email'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
