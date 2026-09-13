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

  static const List<CallModel> mockCalls = [
    CallModel(
      id: '1',
      name: 'Raheel Ahmad',
      status: 'missed',
      time: '(3) 6 Minutes Ago',
      type: 'audio',
      avatar: 'https://i.pravatar.cc/150?u=12',
    ),
    CallModel(
      id: '2',
      name: 'Salwa Batool',
      status: 'outgoing',
      time: '(3) 9 Minutes Ago',
      type: 'video',
      avatar: 'https://i.pravatar.cc/150?u=13',
    ),
    CallModel(
      id: '3',
      name: 'Raheel Ahmad',
      status: 'missed',
      time: '(3) 6 Minutes Ago',
      type: 'audio',
      avatar: 'https://i.pravatar.cc/150?u=12',
    ),
    CallModel(
      id: '4',
      name: 'Salwa Batool',
      status: 'outgoing',
      time: '(3) 9 Minutes Ago',
      type: 'video',
      avatar: 'https://i.pravatar.cc/150?u=13',
    ),
    CallModel(
      id: '5',
      name: 'Raheel Ahmad',
      status: 'missed',
      time: '(3) 6 Minutes Ago',
      type: 'audio',
      avatar: 'https://i.pravatar.cc/150?u=12',
    ),
    CallModel(
      id: '6',
      name: 'Raheel Ahmad',
      status: 'missed',
      time: '(3) 6 Minutes Ago',
      type: 'audio',
      avatar: 'https://i.pravatar.cc/150?u=12',
    ),
  ];
}
