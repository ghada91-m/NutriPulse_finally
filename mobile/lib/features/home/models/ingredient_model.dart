class Ingredient {
  final int id;
  final String name;
  final String? barcode;
  final double proteinPer100g;
  final double carbsPer100g;

  const Ingredient({
    required this.id,
    required this.name,
    this.barcode,
    required this.proteinPer100g,
    required this.carbsPer100g,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    id: json['id'] as int,
    name: json['name'] as String,
    barcode: json['barcode'] as String?,
    proteinPer100g: (json['proteinPer100g'] as num).toDouble(),
    carbsPer100g: (json['carbsPer100g'] as num).toDouble(),
  );
}
