import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:untitled/providers/app_data_provider.dart';
import 'package:untitled/providers/user_provider.dart';
import 'package:untitled/screens/settings_screen.dart';

class LentaScreen extends StatelessWidget {
  const LentaScreen({super.key});

  void _showAddReelDialog(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video == null) return;

    if (!context.mounted) return;

    final TextEditingController descController = TextEditingController();
    final TextEditingController tagController = TextEditingController();
    final user = context.read<UserProvider>().user;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1F26),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Yangi Video Joylash', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Video tanlandi ✅', style: TextStyle(color: Colors.green, fontSize: 14)),
            const SizedBox(height: 20),
            _buildDialogField('Tavsif', descController),
            const SizedBox(height: 15),
            _buildDialogField('Tag', tagController),
            const SizedBox(height: 30),
            Consumer<AppDataProvider>(
              builder: (context, provider, child) {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: provider.isLoading ? null : () async {
                      if (descController.text.isNotEmpty && user != null) {
                        await provider.addReelWithVideo(
                          videoFile: File(video.path),
                          description: descController.text,
                          tag: tagController.text,
                          userName: user.name,
                        );
                        if (context.mounted) Navigator.pop(context);
                      }
                    },
                    child: provider.isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Joylash', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF6366F1))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reels = context.watch<AppDataProvider>().reels;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('MediaWay', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFF1A1F26), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.settings, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(child: Text('Media Lenta (Reels)', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () => _showAddReelDialog(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFFA855F7)]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
                          SizedBox(width: 5),
                          Text('Video Qo\'shish', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: reels.isEmpty
                  ? const Center(child: Text('Hozircha videolar yo\'q', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: reels.length,
                      itemBuilder: (context, index) => _VideoReelCard(reel: reels[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoReelCard extends StatefulWidget {
  final dynamic reel;
  const _VideoReelCard({required this.reel});

  @override
  State<_VideoReelCard> createState() => _VideoReelCardState();
}

class _VideoReelCardState extends State<_VideoReelCard> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl))
      ..initialize().then((_) {
        if (mounted) setState(() { _isInitialized = true; });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundImage: NetworkImage(widget.reel.userImage.isNotEmpty ? widget.reel.userImage : 'https://i.pravatar.cc/150?u=${widget.reel.id}')),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.reel.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(widget.reel.userRole, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11)),
                ])),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _isInitialized
                ? Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      VideoPlayer(_controller),
                      _ControlsOverlay(controller: _controller),
                      VideoProgressIndicator(_controller, allowScrubbing: true, colors: const VideoProgressColors(playedColor: Color(0xFF6366F1))),
                    ],
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.favorite_border, color: Colors.white, size: 24),
                  SizedBox(width: 15),
                  Icon(Icons.chat_bubble_outline, color: Colors.white, size: 24),
                  Spacer(),
                  Icon(Icons.bookmark_border, color: Colors.white, size: 24),
                ]),
                const SizedBox(height: 12),
                Text('${widget.reel.likes} Like', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 5),
                Text(widget.reel.description, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlsOverlay extends StatelessWidget {
  final VideoPlayerController controller;
  const _ControlsOverlay({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.value.isPlaying ? controller.pause() : controller.play(),
      child: Stack(
        children: <Widget>[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 50),
            reverseDuration: const Duration(milliseconds: 200),
            child: controller.value.isPlaying
                ? const SizedBox.shrink()
                : Container(color: Colors.black26, child: const Center(child: Icon(Icons.play_arrow, color: Colors.white, size: 80.0))),
          ),
        ],
      ),
    );
  }
}
