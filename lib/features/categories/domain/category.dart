import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

enum CategoryKind { expense, income }

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String nameEn,
    required String nameBn,
    required CategoryKind kind,

    /// Key into the design layer's icon table (`cart`, `bolt`, ...).
    required String iconKey,

    /// Key into the design layer's colour table (`mint`, `indigo`, ...).
    required String colorKey,
    String? parentId,
  }) = _Category;

  const Category._();

  String name({required bool bangla}) => bangla ? nameBn : nameEn;
}
