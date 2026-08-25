import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/providers/user_provider.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/screens/settings_screen.dart';
import 'package:untitled/screens/admin/user_management_screen.dart';

class LmsScreen extends StatelessWidget {
  const LmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F1219),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, user),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (user.role == 'Talaba') 
                      _buildStudentView(context, user)
                    else if (user.role == 'Ish beruvchi')
                      _buildEmployerView(context)
                    else if (user.role == 'Mentor')
                      _buildMentorView()
                    else 
                      _buildAdminView(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundImage: user.profileImage.isNotEmpty ? NetworkImage(user.profileImage) : null,
                    child: user.profileImage.isEmpty ? const Icon(Icons.person, color: Colors.white, size: 20) : null,
                  ),
                  const Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 5, backgroundColor: Colors.green)),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(user.role, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11)),
                ],
              ),
            ],
          ),
          InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.settings, color: Colors.white70, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentView(BuildContext context, UserModel user) {
    return Column(
      children: [
        _buildCategorySection(['Barcha Kurslar', 'Jurnalistika', 'Videomontaj']),
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: _buildProgressCard(context),
        ),
        _buildRoadmapSection(),
      ],
    );
  }

  Widget _buildEmployerView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kadrlar qidirish', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Sohalar bo\'yicha eng yaxshi talabalarni toping.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 30),
          _buildTalentCard('Shohrux Yuldoshov', 'Motion Designer', '98/100 ball', '4-kurs'),
          _buildTalentCard('Madina Rahimova', 'Jurnalist', '95/100 ball', '3-kurs'),
          _buildTalentCard('Alisher Naimov', 'Video Editor', '92/100 ball', '2-kurs'),
        ],
      ),
    );
  }

  Widget _buildMentorView() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mentor Paneli', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Sizga biriktirilgan talabalar va vazifalar.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 30),
          _buildActionCard('Vazifalarni tekshirish', Icons.assignment_turned_in, Colors.orange, '5 ta yangi'),
          _buildActionCard('Talabalar ro\'yxati', Icons.people, Colors.blue, '24 ta faol'),
          _buildActionCard('Suhbatlar', Icons.chat, Colors.purple, '3 ta yangi xabar'),
        ],
      ),
    );
  }

  Widget _buildAdminView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Boshqaruv Paneli (MTRK)', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Tizimni va ma\'lumotlarni boshqarish.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 30),
          _buildActionCard('Yangi Kurs yuklash', Icons.video_call, Colors.green, 'Kurslar: 12 ta'),
          _buildActionCard(
            'Foydalanuvchilar bazasi',
            Icons.admin_panel_settings,
            Colors.blueAccent,
            'Jami: 1420 ta',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserManagementScreen())),
          ),
          _buildActionCard('Coin Market boshqaruvi', Icons.shopping_bag, Colors.amber, 'Mahsulotlar: 8 ta'),
          _buildActionCard('Hisobotlar (Statistika)', Icons.analytics, Colors.pink, 'Yangi yutuqlar'),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, String subtitle, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F26),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 25, backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildTalentCard(String name, String job, String score, String level) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const CircleAvatar(radius: 25, backgroundColor: Colors.white10, child: Icon(Icons.person, color: Colors.grey)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(job, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(score, style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(level, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(List<String> items) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: items.map((e) => Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: e == items[0] ? const Color(0xFF6366F1) : const Color(0xFF1A1F26),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(e, style: TextStyle(color: e == items[0] ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
        )).toList(),
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.blueAccent.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [Icon(Icons.whatshot, color: Colors.orange, size: 16), SizedBox(width: 5), Text('7 KUNLIK STREAK (FAOL)', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold))]),
            Text('4/12 Dars (33%)', style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 15),
          const Text('Televidenie Asoslari va Efir Qoidalari', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          LinearProgressIndicator(value: 0.33, backgroundColor: Colors.white10, color: const Color(0xFF6366F1), minHeight: 8),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), padding: const EdgeInsets.symmetric(vertical: 15)),
              onPressed: () {},
              child: const Text('2-Darsni Davom Ettirish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmapSection() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Darslar Ketma-ketligi (Roadmap)',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'Modul 2/4',
                style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 20),
          _LessonTile(title: '1.1-Dars: Studiya Chiroqlari', isDone: true),
          _LessonTile(title: '2.1-Dars: Ovoz Tozalash', isDone: false),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final String title;
  final bool isDone;
  const _LessonTile({required this.title, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(isDone ? Icons.check_circle : Icons.lock, color: isDone ? Colors.green : Colors.grey, size: 24),
          const SizedBox(width: 15),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
        ],
      ),
    );
  }
}
