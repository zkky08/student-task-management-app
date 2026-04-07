import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();

  void _sendReset() {
    if (_emailController.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Instruksi reset password telah dikirim')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan email terlebih dahulu')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      body: Center(
        child: Container(
          width: 700,
          height: 420,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lupa Password', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text('Masukkan email yang terdaftar untuk menerima instruksi reset password.', style: GoogleFonts.poppins(color: Colors.black.withOpacity(0.6))),
                const SizedBox(height: 20),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(hintText: 'Email', filled: true, fillColor: const Color(0xFFEFEFEF), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none), prefixIcon: const Icon(Icons.email)),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ElevatedButton(onPressed: _sendReset, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7494EC)), child: Text('Kirim', style: GoogleFonts.poppins())),
                    const SizedBox(width: 12),
                    OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Batal', style: GoogleFonts.poppins())),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
