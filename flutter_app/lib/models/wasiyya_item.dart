class WasiyyaItem {
  final String id;
  final String personName;
  final String requestText;
  final bool isPrayed;
  final String createdAtIso;

  const WasiyyaItem({
    required this.id,
    required this.personName,
    required this.requestText,
    this.isPrayed = false,
    required this.createdAtIso,
  });

  WasiyyaItem copyWith({
    String? personName,
    String? requestText,
    bool? isPrayed,
  }) {
    return WasiyyaItem(
      id: id,
      personName: personName ?? this.personName,
      requestText: requestText ?? this.requestText,
      isPrayed: isPrayed ?? this.isPrayed,
      createdAtIso: createdAtIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'personName': personName,
        'requestText': requestText,
        'isPrayed': isPrayed,
        'createdAtIso': createdAtIso,
      };

  factory WasiyyaItem.fromJson(Map<String, dynamic> json) {
    return WasiyyaItem(
      id: (json['id'] ?? '').toString(),
      personName: (json['personName'] ?? '').toString(),
      requestText: (json['requestText'] ?? '').toString(),
      isPrayed: json['isPrayed'] == true,
      createdAtIso: (json['createdAtIso'] ?? '').toString(),
    );
  }
}
