
class History {
  final int id;
  final String activity;
  final String description;
  final dynamic metadata;
  final dynamic receipt;
  final DateTime? createdAt;

  History({
    required this.id,
    required this.activity,
    required this.description,
    this.metadata,
    this.receipt,
    this.createdAt,
  });

  factory History.fromJson(Map<String, dynamic> json) {
    return History(
      id: int.tryParse(json['id'].toString()) ?? 0,
      activity: json['activity']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      metadata: json['metadata'],
      receipt: json['receipt'],
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
    );
  }
}
