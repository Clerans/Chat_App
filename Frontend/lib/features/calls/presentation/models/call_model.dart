class CallModel {
  final String id;
  final String name;
  final String status; // 'missed', 'outgoing', 'incoming'
  final String time;
  final String type; // 'audio', 'video'
  final String avatar;

  const CallModel({
    required this.id,
    required this.name,
    required this.status,
    required this.time,
    required this.type,
    required this.avatar,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? 'incoming',
      time: json['time']?.toString() ?? '',
      type: json['type']?.toString() ?? 'audio',
      avatar: json['avatar']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'time': time,
      'type': type,
      'avatar': avatar,
    };
  }
}
