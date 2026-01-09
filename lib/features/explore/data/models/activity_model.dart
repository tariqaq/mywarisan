import 'package:cloud_firestore/cloud_firestore.dart';

/// Activity Model
/// Represents a heritage activity/experience in the app
class Activity {
  final String id;
  final String title;
  final String description;
  final String shortDescription;
  final String category;
  final String location;
  final String imageUrl;
  final double price;
  final double rating;
  final int reviewCount;
  final int durationMinutes;
  final int maxParticipants;
  final List<String> highlights;
  final List<String> included;
  final List<String> requirements;
  final String hostName;
  final String hostImageUrl;
  final bool isFeatured;
  final bool isAvailable;
  final DateTime? nextAvailableDate;

  const Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.shortDescription,
    required this.category,
    required this.location,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.durationMinutes,
    required this.maxParticipants,
    required this.highlights,
    required this.included,
    required this.requirements,
    required this.hostName,
    required this.hostImageUrl,
    this.isFeatured = false,
    this.isAvailable = true,
    this.nextAvailableDate,
  });

  /// Duration formatted as string (e.g., "2h 30m")
  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Price formatted as string (e.g., "RM 150")
  String get formattedPrice => 'RM ${price.toStringAsFixed(0)}';

  /// Rating formatted as string (e.g., "4.8")
  String get formattedRating => rating.toStringAsFixed(1);

  /// Copy with method for immutability
  Activity copyWith({
    String? id,
    String? title,
    String? description,
    String? shortDescription,
    String? category,
    String? location,
    String? imageUrl,
    double? price,
    double? rating,
    int? reviewCount,
    int? durationMinutes,
    int? maxParticipants,
    List<String>? highlights,
    List<String>? included,
    List<String>? requirements,
    String? hostName,
    String? hostImageUrl,
    bool? isFeatured,
    bool? isAvailable,
    DateTime? nextAvailableDate,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      category: category ?? this.category,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      highlights: highlights ?? this.highlights,
      included: included ?? this.included,
      requirements: requirements ?? this.requirements,
      hostName: hostName ?? this.hostName,
      hostImageUrl: hostImageUrl ?? this.hostImageUrl,
      isFeatured: isFeatured ?? this.isFeatured,
      isAvailable: isAvailable ?? this.isAvailable,
      nextAvailableDate: nextAvailableDate ?? this.nextAvailableDate,
    );
  }

  /// From JSON factory
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      shortDescription: json['shortDescription'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      imageUrl: json['imageUrl'] as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      durationMinutes: json['durationMinutes'] as int,
      maxParticipants: json['maxParticipants'] as int,
      highlights: List<String>.from(json['highlights'] as List),
      included: List<String>.from(json['included'] as List),
      requirements: List<String>.from(json['requirements'] as List),
      hostName: json['hostName'] as String,
      hostImageUrl: json['hostImageUrl'] as String,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isAvailable: json['isAvailable'] as bool? ?? true,
      nextAvailableDate: json['nextAvailableDate'] != null
          ? DateTime.parse(json['nextAvailableDate'] as String)
          : null,
    );
  }

  /// To JSON method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'category': category,
      'location': location,
      'imageUrl': imageUrl,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'durationMinutes': durationMinutes,
      'maxParticipants': maxParticipants,
      'highlights': highlights,
      'included': included,
      'requirements': requirements,
      'hostName': hostName,
      'hostImageUrl': hostImageUrl,
      'isFeatured': isFeatured,
      'isAvailable': isAvailable,
      'nextAvailableDate': nextAvailableDate?.toIso8601String(),
    };
  }

  /// From Firestore
  factory Activity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Activity(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      shortDescription: data['shortDescription'] as String? ?? '',
      category: data['category'] as String? ?? '',
      location: data['location'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 0,
      maxParticipants: (data['maxParticipants'] as num?)?.toInt() ?? 1,
      highlights: List<String>.from(data['highlights'] as List? ?? []),
      included: List<String>.from(data['included'] as List? ?? []),
      requirements: List<String>.from(data['requirements'] as List? ?? []),
      hostName: data['hostName'] as String? ?? '',
      hostImageUrl: data['hostImageUrl'] as String? ?? '',
      isFeatured: data['isFeatured'] as bool? ?? false,
      isAvailable: data['isAvailable'] as bool? ?? true,
      nextAvailableDate: (data['nextAvailableDate'] as Timestamp?)?.toDate(),
    );
  }

  /// To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'category': category,
      'location': location,
      'imageUrl': imageUrl,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'durationMinutes': durationMinutes,
      'maxParticipants': maxParticipants,
      'highlights': highlights,
      'included': included,
      'requirements': requirements,
      'hostName': hostName,
      'hostImageUrl': hostImageUrl,
      'isFeatured': isFeatured,
      'isAvailable': isAvailable,
      'nextAvailableDate': nextAvailableDate != null
          ? Timestamp.fromDate(nextAvailableDate!)
          : null,
    };
  }
}

/// Category enum for type safety
enum ActivityCategory {
  heritage('Heritage'),
  culinary('Culinary'),
  crafts('Crafts'),
  nature('Nature'),
  culture('Culture');

  final String displayName;
  const ActivityCategory(this.displayName);
}
