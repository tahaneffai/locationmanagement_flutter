/// Car request body for create/update (CarRequest schema).
class CarRequest {
  CarRequest({
    required this.brand,
    required this.model,
    required this.year,
    this.priceSale,
    this.priceRentDay,
    this.availableSale,
    this.availableRent,
  });

  final String brand;
  final String model;
  final int year;
  final double? priceSale;
  final double? priceRentDay;
  final bool? availableSale;
  final bool? availableRent;

  factory CarRequest.fromJson(Map<String, dynamic> json) {
    return CarRequest(
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      priceSale: (json['priceSale'] as num?)?.toDouble(),
      priceRentDay: (json['priceRentDay'] as num?)?.toDouble(),
      availableSale: json['availableSale'] as bool?,
      availableRent: json['availableRent'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'brand': brand,
      'model': model,
      'year': year,
      if (priceSale != null) 'priceSale': priceSale,
      if (priceRentDay != null) 'priceRentDay': priceRentDay,
      if (availableSale != null) 'availableSale': availableSale,
      if (availableRent != null) 'availableRent': availableRent,
    };
  }
}
