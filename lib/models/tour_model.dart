import 'destination_model.dart';

class TourScheduleModel {
  final int id;
  final String startDate;
  final String? endDate;
  final String departureTime;
  final String label;
  final int quota;
  final int remainingQuota;

  const TourScheduleModel({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.departureTime,
    required this.label,
    required this.quota,
    required this.remainingQuota,
  });

  factory TourScheduleModel.fromJson(Map<String, dynamic> json) {
    return TourScheduleModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      startDate: (json['start_date'] ?? '').toString(),
      endDate: json['end_date']?.toString(),
      departureTime: (json['departure_time'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      quota: (json['quota'] as num?)?.toInt() ?? 0,
      remainingQuota: (json['remaining_quota'] as num?)?.toInt() ?? 0,
    );
  }
}

class TourModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String duration;
  final String guideName;
  final String itinerary;
  final String? imageUrl;
  final int availableQuota;
  final double? reviewsAvgRating;
  final String? ownerBusiness;
  final List<TourScheduleModel> schedules;
  final List<ReviewItemModel> reviews;

  const TourModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.guideName,
    required this.itinerary,
    this.imageUrl,
    required this.availableQuota,
    this.reviewsAvgRating,
    this.ownerBusiness,
    this.schedules = const [],
    this.reviews = const [],
  });

  factory TourModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '0') ?? 0.0;

    return TourModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: parsedPrice,
      duration: (json['duration'] ?? '').toString(),
      guideName: (json['guide_name'] ?? '').toString(),
      itinerary: (json['itinerary'] ?? '').toString(),
      imageUrl: json['image_url']?.toString(),
      availableQuota: (json['available_quota'] as num?)?.toInt() ?? 0,
      reviewsAvgRating: (json['reviews_avg_rating'] as num?)?.toDouble(),
      ownerBusiness: json['owner_business']?.toString(),
      schedules: (json['schedules'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => TourScheduleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => ReviewItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
