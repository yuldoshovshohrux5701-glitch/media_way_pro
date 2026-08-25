import 'package:flutter/material.dart';
import 'package:untitled/services/auth_service.dart';
import 'package:untitled/providers/user_provider.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final bool isSignUp;
  final String? name;
  final String? role;

  const OtpScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    this.isSignUp = false,
    this.name,
    this.role,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _verify() async {
    if (_otpController.text.length < 6) return;
    setState(() => _isLoading = true);

    try {
      final credential = await _authService.verifyOtp(
        verificationId: widget.verificationId,
        smsCode: _otpController.text.trim(),
      );

      if (credential != null && widget.isSignUp) {
        // Yangi foydalanuvchini bazaga qo'shish
        await context.read<UserProvider>().createUser(
          uid: credential.user!.uid,
          name: widget.name!,
          phone: widget.phoneNumber,
          role: widget.role!,
        );
      }

      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kod xato!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('SMS Kodni kiriting', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: .center,
              maxLength: 6,
              style: const TextStyle(color: Colors.white, fontSize: 32, letterSpacing: 10),
              decoration: const InputDecoration(counterText: ""),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: _isLoading ? null : _verify,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Tasdiqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
