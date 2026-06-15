class PlanFeature {
  final String name;
  final String value;
  PlanFeature({required this.name, required this.value});

  factory PlanFeature.fromJson(Map<String, dynamic> json) {
    return PlanFeature(
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

class Plan {
  final int id;
  final String name;
  final String? badge;
  final double price;
  final double? discountedPrice;
  final int? discountPercentage;
  final bool isDiscountActive;
  final DateTime? discountEndsAt;
  final int durationInDays;
  final int? freeTrialDays; // Added freeTrialDays
  final List<PlanFeature> features;

  Plan({
    required this.id,
    required this.name,
    this.badge,
    required this.price,
    this.discountedPrice,
    this.discountPercentage,
    required this.isDiscountActive,
    this.discountEndsAt,
    required this.durationInDays,
    this.freeTrialDays,
    required this.features,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'],
      name: json['name'],
      badge: json['badge'],
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      discountedPrice: json['discounted_price'] != null ? double.tryParse(json['discounted_price'].toString()) : null,
      discountPercentage: json['discount_percentage'],
      isDiscountActive: json['is_discount_active'] == 1 || json['is_discount_active'] == true,
      discountEndsAt: json['discount_ends_at'] != null ? DateTime.tryParse(json['discount_ends_at']) : null,
      durationInDays: json['duration_in_days'] ?? 30,
      freeTrialDays: json['free_trial_days'], // Parsed here
      features: (json['features'] as List?)?.map((f) => PlanFeature.fromJson(f)).toList() ?? [],
    );
  }
}
