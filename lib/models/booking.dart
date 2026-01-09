class Booking {
  final int? id;
  final String userName; // ✅ siapa yang buat booking
  final String title;
  final int participants;
  final String dateIso;
  final bool tourGuide;
  final bool transport;
  final bool meal;
  final int total;

  Booking({
    this.id,
    required this.userName,
    required this.title,
    required this.participants,
    required this.dateIso,
    required this.tourGuide,
    required this.transport,
    required this.meal,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userName': userName,
      'title': title,
      'participants': participants,
      'dateIso': dateIso,
      'tourGuide': tourGuide ? 1 : 0,
      'transport': transport ? 1 : 0,
      'meal': meal ? 1 : 0,
      'total': total,
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as int?,
      userName: (map['userName'] ?? 'Guest') as String,
      title: map['title'] as String,
      participants: map['participants'] as int,
      dateIso: map['dateIso'] as String,
      tourGuide: (map['tourGuide'] as int) == 1,
      transport: (map['transport'] as int) == 1,
      meal: (map['meal'] as int) == 1,
      total: map['total'] as int,
    );
  }

  Booking copyWith({
    int? id,
    String? userName,
    String? title,
    int? participants,
    String? dateIso,
    bool? tourGuide,
    bool? transport,
    bool? meal,
    int? total,
  }) {
    return Booking(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      title: title ?? this.title,
      participants: participants ?? this.participants,
      dateIso: dateIso ?? this.dateIso,
      tourGuide: tourGuide ?? this.tourGuide,
      transport: transport ?? this.transport,
      meal: meal ?? this.meal,
      total: total ?? this.total,
    );
  }
}
