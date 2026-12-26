class ShoppingItem {
  final String name;
  bool isBought;

  ShoppingItem({
    required this.name,
    this.isBought = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isBought': isBought,
    };
  }

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      name: json['name'] as String,
      isBought: json['isBought'] as bool? ?? false,
    );
  }
}