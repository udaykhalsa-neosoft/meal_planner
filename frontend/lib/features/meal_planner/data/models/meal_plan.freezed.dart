// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealPlan {

 int get id;@JsonKey(name: 'week_start_date') String get weekStartDate;@JsonKey(name: 'share_token') String? get shareToken; List<MealPlanItem> get items;
/// Create a copy of MealPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanCopyWith<MealPlan> get copyWith => _$MealPlanCopyWithImpl<MealPlan>(this as MealPlan, _$identity);

  /// Serializes this MealPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.weekStartDate, weekStartDate) || other.weekStartDate == weekStartDate)&&(identical(other.shareToken, shareToken) || other.shareToken == shareToken)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,weekStartDate,shareToken,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'MealPlan(id: $id, weekStartDate: $weekStartDate, shareToken: $shareToken, items: $items)';
}


}

/// @nodoc
abstract mixin class $MealPlanCopyWith<$Res>  {
  factory $MealPlanCopyWith(MealPlan value, $Res Function(MealPlan) _then) = _$MealPlanCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'week_start_date') String weekStartDate,@JsonKey(name: 'share_token') String? shareToken, List<MealPlanItem> items
});




}
/// @nodoc
class _$MealPlanCopyWithImpl<$Res>
    implements $MealPlanCopyWith<$Res> {
  _$MealPlanCopyWithImpl(this._self, this._then);

  final MealPlan _self;
  final $Res Function(MealPlan) _then;

/// Create a copy of MealPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? weekStartDate = null,Object? shareToken = freezed,Object? items = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,weekStartDate: null == weekStartDate ? _self.weekStartDate : weekStartDate // ignore: cast_nullable_to_non_nullable
as String,shareToken: freezed == shareToken ? _self.shareToken : shareToken // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MealPlanItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [MealPlan].
extension MealPlanPatterns on MealPlan {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlan() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlan value)  $default,){
final _that = this;
switch (_that) {
case _MealPlan():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlan value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlan() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'week_start_date')  String weekStartDate, @JsonKey(name: 'share_token')  String? shareToken,  List<MealPlanItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlan() when $default != null:
return $default(_that.id,_that.weekStartDate,_that.shareToken,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'week_start_date')  String weekStartDate, @JsonKey(name: 'share_token')  String? shareToken,  List<MealPlanItem> items)  $default,) {final _that = this;
switch (_that) {
case _MealPlan():
return $default(_that.id,_that.weekStartDate,_that.shareToken,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'week_start_date')  String weekStartDate, @JsonKey(name: 'share_token')  String? shareToken,  List<MealPlanItem> items)?  $default,) {final _that = this;
switch (_that) {
case _MealPlan() when $default != null:
return $default(_that.id,_that.weekStartDate,_that.shareToken,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlan implements MealPlan {
  const _MealPlan({required this.id, @JsonKey(name: 'week_start_date') required this.weekStartDate, @JsonKey(name: 'share_token') this.shareToken, final  List<MealPlanItem> items = const []}): _items = items;
  factory _MealPlan.fromJson(Map<String, dynamic> json) => _$MealPlanFromJson(json);

@override final  int id;
@override@JsonKey(name: 'week_start_date') final  String weekStartDate;
@override@JsonKey(name: 'share_token') final  String? shareToken;
 final  List<MealPlanItem> _items;
@override@JsonKey() List<MealPlanItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of MealPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanCopyWith<_MealPlan> get copyWith => __$MealPlanCopyWithImpl<_MealPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.weekStartDate, weekStartDate) || other.weekStartDate == weekStartDate)&&(identical(other.shareToken, shareToken) || other.shareToken == shareToken)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,weekStartDate,shareToken,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'MealPlan(id: $id, weekStartDate: $weekStartDate, shareToken: $shareToken, items: $items)';
}


}

/// @nodoc
abstract mixin class _$MealPlanCopyWith<$Res> implements $MealPlanCopyWith<$Res> {
  factory _$MealPlanCopyWith(_MealPlan value, $Res Function(_MealPlan) _then) = __$MealPlanCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'week_start_date') String weekStartDate,@JsonKey(name: 'share_token') String? shareToken, List<MealPlanItem> items
});




}
/// @nodoc
class __$MealPlanCopyWithImpl<$Res>
    implements _$MealPlanCopyWith<$Res> {
  __$MealPlanCopyWithImpl(this._self, this._then);

  final _MealPlan _self;
  final $Res Function(_MealPlan) _then;

/// Create a copy of MealPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? weekStartDate = null,Object? shareToken = freezed,Object? items = null,}) {
  return _then(_MealPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,weekStartDate: null == weekStartDate ? _self.weekStartDate : weekStartDate // ignore: cast_nullable_to_non_nullable
as String,shareToken: freezed == shareToken ? _self.shareToken : shareToken // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MealPlanItem>,
  ));
}


}


/// @nodoc
mixin _$MealPlanItem {

 int get id; int get recipe;@JsonKey(name: 'recipe_detail') Recipe? get recipeDetail;@JsonKey(name: 'day_of_week') int get dayOfWeek;@JsonKey(name: 'meal_type') String get mealType;
/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanItemCopyWith<MealPlanItem> get copyWith => _$MealPlanItemCopyWithImpl<MealPlanItem>(this as MealPlanItem, _$identity);

  /// Serializes this MealPlanItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlanItem&&(identical(other.id, id) || other.id == id)&&(identical(other.recipe, recipe) || other.recipe == recipe)&&(identical(other.recipeDetail, recipeDetail) || other.recipeDetail == recipeDetail)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.mealType, mealType) || other.mealType == mealType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,recipe,recipeDetail,dayOfWeek,mealType);

@override
String toString() {
  return 'MealPlanItem(id: $id, recipe: $recipe, recipeDetail: $recipeDetail, dayOfWeek: $dayOfWeek, mealType: $mealType)';
}


}

/// @nodoc
abstract mixin class $MealPlanItemCopyWith<$Res>  {
  factory $MealPlanItemCopyWith(MealPlanItem value, $Res Function(MealPlanItem) _then) = _$MealPlanItemCopyWithImpl;
@useResult
$Res call({
 int id, int recipe,@JsonKey(name: 'recipe_detail') Recipe? recipeDetail,@JsonKey(name: 'day_of_week') int dayOfWeek,@JsonKey(name: 'meal_type') String mealType
});


$RecipeCopyWith<$Res>? get recipeDetail;

}
/// @nodoc
class _$MealPlanItemCopyWithImpl<$Res>
    implements $MealPlanItemCopyWith<$Res> {
  _$MealPlanItemCopyWithImpl(this._self, this._then);

  final MealPlanItem _self;
  final $Res Function(MealPlanItem) _then;

/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipe = null,Object? recipeDetail = freezed,Object? dayOfWeek = null,Object? mealType = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,recipe: null == recipe ? _self.recipe : recipe // ignore: cast_nullable_to_non_nullable
as int,recipeDetail: freezed == recipeDetail ? _self.recipeDetail : recipeDetail // ignore: cast_nullable_to_non_nullable
as Recipe?,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get recipeDetail {
    if (_self.recipeDetail == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.recipeDetail!, (value) {
    return _then(_self.copyWith(recipeDetail: value));
  });
}
}


/// Adds pattern-matching-related methods to [MealPlanItem].
extension MealPlanItemPatterns on MealPlanItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlanItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlanItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlanItem value)  $default,){
final _that = this;
switch (_that) {
case _MealPlanItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlanItem value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlanItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int recipe, @JsonKey(name: 'recipe_detail')  Recipe? recipeDetail, @JsonKey(name: 'day_of_week')  int dayOfWeek, @JsonKey(name: 'meal_type')  String mealType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlanItem() when $default != null:
return $default(_that.id,_that.recipe,_that.recipeDetail,_that.dayOfWeek,_that.mealType);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int recipe, @JsonKey(name: 'recipe_detail')  Recipe? recipeDetail, @JsonKey(name: 'day_of_week')  int dayOfWeek, @JsonKey(name: 'meal_type')  String mealType)  $default,) {final _that = this;
switch (_that) {
case _MealPlanItem():
return $default(_that.id,_that.recipe,_that.recipeDetail,_that.dayOfWeek,_that.mealType);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int recipe, @JsonKey(name: 'recipe_detail')  Recipe? recipeDetail, @JsonKey(name: 'day_of_week')  int dayOfWeek, @JsonKey(name: 'meal_type')  String mealType)?  $default,) {final _that = this;
switch (_that) {
case _MealPlanItem() when $default != null:
return $default(_that.id,_that.recipe,_that.recipeDetail,_that.dayOfWeek,_that.mealType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlanItem implements MealPlanItem {
  const _MealPlanItem({required this.id, required this.recipe, @JsonKey(name: 'recipe_detail') this.recipeDetail, @JsonKey(name: 'day_of_week') required this.dayOfWeek, @JsonKey(name: 'meal_type') required this.mealType});
  factory _MealPlanItem.fromJson(Map<String, dynamic> json) => _$MealPlanItemFromJson(json);

@override final  int id;
@override final  int recipe;
@override@JsonKey(name: 'recipe_detail') final  Recipe? recipeDetail;
@override@JsonKey(name: 'day_of_week') final  int dayOfWeek;
@override@JsonKey(name: 'meal_type') final  String mealType;

/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanItemCopyWith<_MealPlanItem> get copyWith => __$MealPlanItemCopyWithImpl<_MealPlanItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlanItem&&(identical(other.id, id) || other.id == id)&&(identical(other.recipe, recipe) || other.recipe == recipe)&&(identical(other.recipeDetail, recipeDetail) || other.recipeDetail == recipeDetail)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.mealType, mealType) || other.mealType == mealType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,recipe,recipeDetail,dayOfWeek,mealType);

@override
String toString() {
  return 'MealPlanItem(id: $id, recipe: $recipe, recipeDetail: $recipeDetail, dayOfWeek: $dayOfWeek, mealType: $mealType)';
}


}

/// @nodoc
abstract mixin class _$MealPlanItemCopyWith<$Res> implements $MealPlanItemCopyWith<$Res> {
  factory _$MealPlanItemCopyWith(_MealPlanItem value, $Res Function(_MealPlanItem) _then) = __$MealPlanItemCopyWithImpl;
@override @useResult
$Res call({
 int id, int recipe,@JsonKey(name: 'recipe_detail') Recipe? recipeDetail,@JsonKey(name: 'day_of_week') int dayOfWeek,@JsonKey(name: 'meal_type') String mealType
});


@override $RecipeCopyWith<$Res>? get recipeDetail;

}
/// @nodoc
class __$MealPlanItemCopyWithImpl<$Res>
    implements _$MealPlanItemCopyWith<$Res> {
  __$MealPlanItemCopyWithImpl(this._self, this._then);

  final _MealPlanItem _self;
  final $Res Function(_MealPlanItem) _then;

/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipe = null,Object? recipeDetail = freezed,Object? dayOfWeek = null,Object? mealType = null,}) {
  return _then(_MealPlanItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,recipe: null == recipe ? _self.recipe : recipe // ignore: cast_nullable_to_non_nullable
as int,recipeDetail: freezed == recipeDetail ? _self.recipeDetail : recipeDetail // ignore: cast_nullable_to_non_nullable
as Recipe?,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of MealPlanItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get recipeDetail {
    if (_self.recipeDetail == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.recipeDetail!, (value) {
    return _then(_self.copyWith(recipeDetail: value));
  });
}
}

// dart format on
