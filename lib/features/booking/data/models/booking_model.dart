import 'package:cloud_firestore/cloud_firestore.dart';

/// Booking Model
/// Represents a booking in the app
class Booking {
  final String id;
  final String activityId;
  final String activityName;
  final String? activityImage;
  final String? userId;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final DateTime selectedDate;
  final TimeSlot? selectedTimeSlot;
  final int numberOfParticipants;
  final double pricePerPerson;
  final double totalAmount;
  final BookingStatus status;
  final String? specialRequests;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final String? paymentId;

  const Booking({
    required this.id,
    required this.activityId,
    required this.activityName,
    this.activityImage,
    this.userId,
    this.userName,
    this.userEmail,
    this.userPhone,
    required this.selectedDate,
    this.selectedTimeSlot,
    required this.numberOfParticipants,
    required this.pricePerPerson,
    this.totalAmount = 0,
    required this.status,
    this.specialRequests,
    required this.createdAt,
    this.confirmedAt,
    this.paymentId,
  });

  /// Format date as string
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${selectedDate.day} ${months[selectedDate.month - 1]} ${selectedDate.year}';
  }

  /// Format price
  String get formattedTotal => 'RM ${totalAmount.toStringAsFixed(2)}';
  String get formattedPricePerPerson => 'RM ${pricePerPerson.toStringAsFixed(0)}';

  /// Copy with method
  Booking copyWith({
    String? id,
    String? activityId,
    String? activityName,
    String? activityImage,
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    DateTime? selectedDate,
    TimeSlot? selectedTimeSlot,
    int? numberOfParticipants,
    double? pricePerPerson,
    double? totalAmount,
    BookingStatus? status,
    String? specialRequests,
    DateTime? createdAt,
    DateTime? confirmedAt,
    String? paymentId,
  }) {
    return Booking(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      activityName: activityName ?? this.activityName,
      activityImage: activityImage ?? this.activityImage,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      numberOfParticipants: numberOfParticipants ?? this.numberOfParticipants,
      pricePerPerson: pricePerPerson ?? this.pricePerPerson,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      specialRequests: specialRequests ?? this.specialRequests,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  /// From JSON
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      activityId: json['activityId'] as String,
      activityName: json['activityName'] as String,
      activityImage: json['activityImage'] as String?,
      userId: json['userId'] as String?,
      userName: json['userName'] as String?,
      userEmail: json['userEmail'] as String?,
      userPhone: json['userPhone'] as String?,
      selectedDate: DateTime.parse(json['selectedDate'] as String),
      selectedTimeSlot: json['selectedTimeSlot'] != null
          ? TimeSlot.fromJson(json['selectedTimeSlot'] as Map<String, dynamic>)
          : null,
      numberOfParticipants: json['numberOfParticipants'] as int,
      pricePerPerson: (json['pricePerPerson'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      status: BookingStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      specialRequests: json['specialRequests'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.parse(json['confirmedAt'] as String)
          : null,
      paymentId: json['paymentId'] as String?,
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activityId': activityId,
      'activityName': activityName,
      'activityImage': activityImage,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'selectedDate': selectedDate.toIso8601String(),
      'selectedTimeSlot': selectedTimeSlot?.toJson(),
      'numberOfParticipants': numberOfParticipants,
      'pricePerPerson': pricePerPerson,
      'totalAmount': totalAmount,
      'status': status.name,
      'specialRequests': specialRequests,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'paymentId': paymentId,
    };
  }

  /// From Firestore
  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      activityId: data['activityId'] as String? ?? '',
      activityName: data['activityName'] as String? ?? '',
      activityImage: data['activityImage'] as String?,
      userId: data['userId'] as String?,
      userName: data['userName'] as String?,
      userEmail: data['userEmail'] as String?,
      userPhone: data['userPhone'] as String?,
      selectedDate: (data['selectedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      selectedTimeSlot: data['selectedTimeSlot'] != null
          ? TimeSlot.fromJson(data['selectedTimeSlot'] as Map<String, dynamic>)
          : null,
      numberOfParticipants: data['numberOfParticipants'] as int? ?? 1,
      pricePerPerson: (data['pricePerPerson'] as num?)?.toDouble() ?? 0,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0,
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (data['status'] as String?),
        orElse: () => BookingStatus.pending,
      ),
      specialRequests: data['specialRequests'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      confirmedAt: (data['confirmedAt'] as Timestamp?)?.toDate(),
      paymentId: data['paymentId'] as String?,
    );
  }

  /// To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'activityId': activityId,
      'activityName': activityName,
      'activityImage': activityImage,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'selectedDate': Timestamp.fromDate(selectedDate),
      'selectedTimeSlot': selectedTimeSlot?.toJson(),
      'numberOfParticipants': numberOfParticipants,
      'pricePerPerson': pricePerPerson,
      'totalAmount': totalAmount,
      'status': status.name,
      'specialRequests': specialRequests,
      'createdAt': Timestamp.fromDate(createdAt),
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'paymentId': paymentId,
    };
  }
}

/// Booking Status
enum BookingStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  completed('Completed'),
  cancelled('Cancelled'),
  refunded('Refunded');

  final String displayName;
  const BookingStatus(this.displayName);
}

/// Time Slot
class TimeSlot {
  final String id;
  final String time;
  final bool isAvailable;
  final int spotsLeft;

  const TimeSlot({
    required this.id,
    required this.time,
    this.isAvailable = true,
    this.spotsLeft = 8,
  });

  /// Display time format
  String get displayTime => time;

  /// From JSON
  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'] as String,
      time: json['time'] as String,
      isAvailable: json['isAvailable'] as bool? ?? true,
      spotsLeft: json['spotsLeft'] as int? ?? 8,
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'time': time,
      'isAvailable': isAvailable,
      'spotsLeft': spotsLeft,
    };
  }
}
