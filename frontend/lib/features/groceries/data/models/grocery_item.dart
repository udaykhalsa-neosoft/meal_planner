import 'package:freezed_annotation/freezed_annotation.dart';

part 'grocery_item.freezed.dart';
part 'grocery_item.g.dart';

@freezed
abstract class GroceryItem with _$GroceryItem {
  const factory GroceryItem({
    required String name,
    required double quantity,
    required String unit,
    required String category,
  }) = _GroceryItem;

  factory GroceryItem.fromJson(Map<String, dynamic> json) =>
      _$GroceryItemFromJson(json);
}
