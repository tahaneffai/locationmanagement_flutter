/// Car response model from catalog API.
class Car {
  Car({
    this.id,
    this.brand,
    this.model,
    this.year,
    this.priceSale,
    this.priceRentDay,
    this.availableSale,
    this.availableRent,
    this.createdAt,
  });

  final String? id;
  final String? brand;
  final String? model;
  final int? year;
  final double? priceSale;
  final double? priceRentDay;
  final bool? availableSale;
  final bool? availableRent;
  final String? createdAt;

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'] as String?,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      year: json['year'] as int?,
      priceSale: (json['priceSale'] as num?)?.toDouble(),
      priceRentDay: (json['priceRentDay'] as num?)?.toDouble(),
      availableSale: json['availableSale'] as bool?,
      availableRent: json['availableRent'] as bool?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (priceSale != null) 'priceSale': priceSale,
      if (priceRentDay != null) 'priceRentDay': priceRentDay,
      if (availableSale != null) 'availableSale': availableSale,
      if (availableRent != null) 'availableRent': availableRent,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }
}
