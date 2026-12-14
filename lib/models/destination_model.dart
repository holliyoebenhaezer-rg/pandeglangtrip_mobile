class DestinationScheduleModel {
  final int id;
  final String visitDate;
  final String openTime;
  final String closeTime;
  final String label;
  final int quota;
  final int remainingQuota;

  const DestinationScheduleModel({
    required this.id,
    required this.visitDate,
    required this.openTime,
    required this.closeTime,
    required this.label,
    required this.quota,
    required this.remainingQuota,
  });

  factory DestinationScheduleModel.fromJson(Map<String, dynamic> json) {
    return DestinationScheduleModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      visitDate: (json['visit_date'] ?? '').toString(),
      openTime: (json['open_time'] ?? '').toString(),
      closeTime: (json['close_time'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      quota: (json['quota'] as num?)?.toInt() ?? 0,
      remainingQuota: (json['remaining_quota'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReviewItemModel {
  final int id;
  final String userName;
  final int rating;
  final String? comment;

  const ReviewItemModel({
    required this.id,
    required this.userName,
    required this.rating,
    this.comment,
  });

  factory ReviewItemModel.fromJson(Map<String, dynamic> json) {
    return ReviewItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userName: (json['user_name'] ?? 'Wisatawan').toString(),
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString(),
    );
  }
}

class DestinationModel {
  final int id;
  final String name;
  final String category;
  final String location;
  final String? features;
  final String description;
  final double price;
  final String? imageUrl;
  final int availableQuota;
  final double? reviewsAvgRating;
  final int? recommendationScore;
  final String? recommendationReason;
  final String? ownerBusiness;
  final List<DestinationScheduleModel> schedules;
  final List<ReviewItemModel> reviews;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    this.features,
    required this.description,
    required this.price,
    this.imageUrl,
    required this.availableQuota,
    this.reviewsAvgRating,
    this.recommendationScore,
    this.recommendationReason,
    this.ownerBusiness,
    this.schedules = const [],
    this.reviews = const [],
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '0') ?? 0.0;

    return DestinationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      features: json['features']?.toString(),
      description: (json['description'] ?? '').toString(),
      price: parsedPrice,
      imageUrl: json['image_url']?.toString(),
      availableQuota: (json['available_quota'] as num?)?.toInt() ?? 0,
      reviewsAvgRating: (json['reviews_avg_rating'] as num?)?.toDouble(),
      recommendationScore: (json['recommendation_score'] as num?)?.toInt(),
      recommendationReason: json['recommendation_reason']?.toString(),
      ownerBusiness: json['owner_business']?.toString(),
      schedules: (json['schedules'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => DestinationScheduleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => ReviewItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
