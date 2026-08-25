import 'package:flutter/material.dart';
import 'package:untitled/services/auth_service.dart';
import 'package:untitled/screens/otp_screen.dart';

class RegistrationScreen extends StatefulWidget {
  final String role;
  const RegistrationScreen({super.key, required this.role});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(text: "+998");
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _signUp() async {
    if (_nameController.text.isEmpty || _phoneController.text.length < 9) return;
    setState(() => _isLoading = true);

    await _authService.sendOtp(
      phoneNumber: _phoneController.text.trim(),
      onCodeSent: (id) {
        setState(() => _isLoading = false);
        Navigator.push(context, MaterialPageRoute(builder: (_) => OtpScreen(
          verificationId: id,
          phoneNumber: _phoneController.text.trim(),
          isSignUp: true,
          name: _nameController.text,
          role: widget.role,
        )));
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ma\'lumotlarni kiriting', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            Text('Rol: ${widget.role}', style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            _buildField('To\'liq ismingiz', _nameController, Icons.person),
            const SizedBox(height: 20),
            _buildField('Telefon raqamingiz', _phoneController, Icons.phone, type: TextInputType.phone),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: _isLoading ? null : _signUp,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Davom etish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {TextInputType type = TextInputType.text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)),
      child: TextField(
        controller: controller,
        keyboardType: type,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.grey), border: InputBorder.none, icon: Icon(icon, color: Color(0xFF6366F1))),
      ),
    );
  }
}
