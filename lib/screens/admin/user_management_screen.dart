import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Foydalanuvchilar bazasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Foydalanuvchilar yo\'q', style: TextStyle(color: Colors.grey)));
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userData = users[index].data() as Map<String, dynamic>;
              final String userId = users[index].id;
              final String name = userData['name'] ?? 'Noma\'lum';
              final String role = userData['role'] ?? 'Talaba';
              final String phone = userData['phone'] ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F26),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.person, color: Colors.grey)),
                  title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('$role • $phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) async {
                      await FirebaseFirestore.instance.collection('users').doc(userId).update({'role': value});
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name endi $value!')));
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'Talaba', child: Text('Talaba qilish')),
                      const PopupMenuItem(value: 'Mentor', child: Text('Mentor qilish')),
                      const PopupMenuItem(value: 'Ish beruvchi', child: Text('Ish beruvchi qilish')),
                      const PopupMenuItem(value: 'Admin', child: Text('Admin qilish')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
