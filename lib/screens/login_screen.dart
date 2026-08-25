import 'package:flutter/material.dart';
import 'package:untitled/services/auth_service.dart';
import 'package:untitled/screens/otp_screen.dart';
import 'package:untitled/providers/user_provider.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController(text: "+998");
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _checkAndSend() async {
    String phone = _phoneController.text.trim();
    if (phone.length < 9) return;

    setState(() => _isLoading = true);

    // Bazada bor-yo'qligini tekshirish
    bool exists = await context.read<UserProvider>().checkUserByPhone(phone);

    if (!exists) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Siz oldin ro\'yxatdan o\'tmagansiz!'), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    await _authService.sendOtp(
      phoneNumber: phone,
      onCodeSent: (id) {
        setState(() => _isLoading = false);
        Navigator.push(context, MaterialPageRoute(builder: (_) => OtpScreen(verificationId: id, phoneNumber: phone)));
      },
      onFailed: (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Xato: ${e.message}')));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Xush kelibsiz!', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Tizimga kirish uchun raqamingizni kiriting.', style: TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)),
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: const InputDecoration(border: InputBorder.none, icon: Icon(Icons.phone, color: Color(0xFF6366F1))),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: _isLoading ? null : _checkAndSend,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Kodni yuborish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
