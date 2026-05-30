class Signal {
  const Signal({
    required this.id,
    required this.senderId,
    required this.signaledUserId,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String signaledUserId;
  final String reason;
  final DateTime createdAt;

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'senderId': senderId,
      'signaledUserId': signaledUserId,
      'reason': reason,
      'createdAt': createdAt,
    };
  }

  factory Signal.fromFirestore(Map<String, dynamic> data) {
    return Signal(
      id: data['id'] as String,
      senderId: data['senderId'] as String,
      signaledUserId: data['signaledUserId'] as String,
      reason: data['reason'] as String,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }
}
