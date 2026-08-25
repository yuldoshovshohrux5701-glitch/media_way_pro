class ReelModel {
  final String id;
  final String userName;
  final String userRole;
  final String userImage;
  final String videoUrl;
  final String description;
  final int likes;
  final String tag;

  ReelModel({
    required this.id,
    required this.userName,
    required this.userRole,
    required this.userImage,
    required this.videoUrl,
    required this.description,
    required this.likes,
    required this.tag,
  });

  factory ReelModel.fromMap(String id, Map<String, dynamic> data) {
    return ReelModel(
      id: id,
      userName: data['userName'] ?? '',
      userRole: data['userRole'] ?? '',
      userImage: data['userImage'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      description: data['description'] ?? '',
      likes: data['likes'] ?? 0,
      tag: data['tag'] ?? '',
    );
  }
}
