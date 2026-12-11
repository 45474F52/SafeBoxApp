// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cards_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CardsListFilters {

 String get query; String? get selectedTag; bool get favoritesOnly; CardsSortBy get sortBy; String? get selectedBank; bool get expiringOnly;
/// Create a copy of CardsListFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardsListFiltersCopyWith<CardsListFilters> get copyWith => _$CardsListFiltersCopyWithImpl<CardsListFilters>(this as CardsListFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CardsListFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsListFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.favoritesOnly, _this.favoritesOnly) || other.favoritesOnly == _this.favoritesOnly)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.selectedBank, _this.selectedBank) || other.selectedBank == _this.selectedBank)&&(identical(other.expiringOnly, _this.expiringOnly) || other.expiringOnly == _this.expiringOnly));
}


@override
int get hashCode {
  final _this = this as CardsListFilters;
  return Object.hash(runtimeType,_this.query,_this.selectedTag,_this.favoritesOnly,_this.sortBy,_this.selectedBank,_this.expiringOnly);
}

@override
String toString() {
  final _this = this as CardsListFilters;
  return 'CardsListFilters(query: ${_this.query}, selectedTag: ${_this.selectedTag}, favoritesOnly: ${_this.favoritesOnly}, sortBy: ${_this.sortBy}, selectedBank: ${_this.selectedBank}, expiringOnly: ${_this.expiringOnly})';
}


}

/// @nodoc
abstract mixin class $CardsListFiltersCopyWith<$Res>  {
  factory $CardsListFiltersCopyWith(CardsListFilters value, $Res Function(CardsListFilters) _then) = _$CardsListFiltersCopyWithImpl;
@useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, CardsSortBy sortBy, String? selectedBank, bool expiringOnly
});




}
/// @nodoc
class _$CardsListFiltersCopyWithImpl<$Res>
    implements $CardsListFiltersCopyWith<$Res> {
  _$CardsListFiltersCopyWithImpl(this._self, this._then);

  final CardsListFilters _self;
  final $Res Function(CardsListFilters) _then;

/// Create a copy of CardsListFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? selectedBank = freezed,Object? expiringOnly = null,}) {
  return _then(CardsListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as CardsSortBy,selectedBank: freezed == selectedBank ? _self.selectedBank : selectedBank // ignore: cast_nullable_to_non_nullable
as String?,expiringOnly: null == expiringOnly ? _self.expiringOnly : expiringOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CardsListFilters].
extension CardsListFiltersPatterns on CardsListFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CardsListFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CardsListFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CardsListFilters value)  $default,){
final _that = this;
switch (_that) {
case _CardsListFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CardsListFilters value)?  $default,){
final _that = this;
switch (_that) {
case _CardsListFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  CardsSortBy sortBy,  String? selectedBank,  bool expiringOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CardsListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedBank,_that.expiringOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  CardsSortBy sortBy,  String? selectedBank,  bool expiringOnly)  $default,) {final _that = this;
switch (_that) {
case _CardsListFilters():
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedBank,_that.expiringOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? selectedTag,  bool favoritesOnly,  CardsSortBy sortBy,  String? selectedBank,  bool expiringOnly)?  $default,) {final _that = this;
switch (_that) {
case _CardsListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedBank,_that.expiringOnly);case _:
  return null;

}
}

}

/// @nodoc


class _CardsListFilters implements CardsListFilters {
  const _CardsListFilters({this.query = '', this.selectedTag, this.favoritesOnly = false, this.sortBy = CardsSortBy.updatedAtDesc, this.selectedBank, this.expiringOnly = false});
  

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override@JsonKey() final  bool favoritesOnly;
@override@JsonKey() final  CardsSortBy sortBy;
@override final  String? selectedBank;
@override@JsonKey() final  bool expiringOnly;

/// Create a copy of CardsListFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardsListFiltersCopyWith<_CardsListFilters> get copyWith => __$CardsListFiltersCopyWithImpl<_CardsListFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardsListFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.favoritesOnly, favoritesOnly) || other.favoritesOnly == favoritesOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.selectedBank, selectedBank) || other.selectedBank == selectedBank)&&(identical(other.expiringOnly, expiringOnly) || other.expiringOnly == expiringOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,selectedTag,favoritesOnly,sortBy,selectedBank,expiringOnly);
}

@override
String toString() {
    return 'CardsListFilters(query: $query, selectedTag: $selectedTag, favoritesOnly: $favoritesOnly, sortBy: $sortBy, selectedBank: $selectedBank, expiringOnly: $expiringOnly)';
}


}

/// @nodoc
abstract mixin class _$CardsListFiltersCopyWith<$Res> implements $CardsListFiltersCopyWith<$Res> {
  factory _$CardsListFiltersCopyWith(_CardsListFilters value, $Res Function(_CardsListFilters) _then) = __$CardsListFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, CardsSortBy sortBy, String? selectedBank, bool expiringOnly
});




}
/// @nodoc
class __$CardsListFiltersCopyWithImpl<$Res>
    implements _$CardsListFiltersCopyWith<$Res> {
  __$CardsListFiltersCopyWithImpl(this._self, this._then);

  final _CardsListFilters _self;
  final $Res Function(_CardsListFilters) _then;

/// Create a copy of CardsListFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? selectedBank = freezed,Object? expiringOnly = null,}) {
  return _then(_CardsListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as CardsSortBy,selectedBank: freezed == selectedBank ? _self.selectedBank : selectedBank // ignore: cast_nullable_to_non_nullable
as String?,expiringOnly: null == expiringOnly ? _self.expiringOnly : expiringOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CardsListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CardsListViewState()';
}


}

/// @nodoc
class $CardsListViewStateCopyWith<$Res>  {
$CardsListViewStateCopyWith(CardsListViewState _, $Res Function(CardsListViewState) __);
}


/// Adds pattern-matching-related methods to [CardsListViewState].
extension CardsListViewStatePatterns on CardsListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CardsListLoading value)?  loading,TResult Function( CardsListLoaded value)?  loaded,TResult Function( CardsListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CardsListLoading() when loading != null:
return loading(_that);case CardsListLoaded() when loaded != null:
return loaded(_that);case CardsListError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CardsListLoading value)  loading,required TResult Function( CardsListLoaded value)  loaded,required TResult Function( CardsListError value)  error,}){
final _that = this;
switch (_that) {
case CardsListLoading():
return loading(_that);case CardsListLoaded():
return loaded(_that);case CardsListError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CardsListLoading value)?  loading,TResult? Function( CardsListLoaded value)?  loaded,TResult? Function( CardsListError value)?  error,}){
final _that = this;
switch (_that) {
case CardsListLoading() when loading != null:
return loading(_that);case CardsListLoaded() when loaded != null:
return loaded(_that);case CardsListError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<BankCard> items,  int totalCount,  List<String> availableTags,  List<String> availableBanks,  CardsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CardsListLoading() when loading != null:
return loading();case CardsListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableBanks,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case CardsListError() when error != null:
return error(_that.messageKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<BankCard> items,  int totalCount,  List<String> availableTags,  List<String> availableBanks,  CardsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case CardsListLoading():
return loading();case CardsListLoaded():
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableBanks,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case CardsListError():
return error(_that.messageKey);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<BankCard> items,  int totalCount,  List<String> availableTags,  List<String> availableBanks,  CardsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case CardsListLoading() when loading != null:
return loading();case CardsListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableBanks,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case CardsListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class CardsListLoading extends CardsListViewState {
  const CardsListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CardsListViewState.loading()';
}


}




/// @nodoc


class CardsListLoaded extends CardsListViewState {
  const CardsListLoaded({required  List<BankCard> items, required this.totalCount, required  List<String> availableTags, required  List<String> availableBanks, required this.filters, required this.isRefreshing, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _items = items,_availableTags = availableTags,_availableBanks = availableBanks,_selectedIds = selectedIds,super._();
  

 final  List<BankCard> _items;
 List<BankCard> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  int totalCount;
 final  List<String> _availableTags;
 List<String> get availableTags {
  if (_availableTags is EqualUnmodifiableListView) return _availableTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableTags);
}

 final  List<String> _availableBanks;
 List<String> get availableBanks {
  if (_availableBanks is EqualUnmodifiableListView) return _availableBanks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableBanks);
}

 final  CardsListFilters filters;
 final  bool isRefreshing;
 final  String? refreshErrorKey;
@JsonKey() final  bool isSelectionMode;
 final  Set<String> _selectedIds;
@JsonKey() Set<String> get selectedIds {
  if (_selectedIds is EqualUnmodifiableSetView) return _selectedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedIds);
}


/// Create a copy of CardsListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardsListLoadedCopyWith<CardsListLoaded> get copyWith => _$CardsListLoadedCopyWithImpl<CardsListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsListLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.availableTags, _availableTags)&&const DeepCollectionEquality().equals(other.availableBanks, _availableBanks)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,const DeepCollectionEquality().hash(_availableTags),const DeepCollectionEquality().hash(_availableBanks),filters,isRefreshing,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'CardsListViewState.loaded(items: $items, totalCount: $totalCount, availableTags: $availableTags, availableBanks: $availableBanks, filters: $filters, isRefreshing: $isRefreshing, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $CardsListLoadedCopyWith<$Res> implements $CardsListViewStateCopyWith<$Res> {
  factory $CardsListLoadedCopyWith(CardsListLoaded value, $Res Function(CardsListLoaded) _then) = _$CardsListLoadedCopyWithImpl;
@useResult
$Res call({
 List<BankCard> items, int totalCount, List<String> availableTags, List<String> availableBanks, CardsListFilters filters, bool isRefreshing, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});


$CardsListFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$CardsListLoadedCopyWithImpl<$Res>
    implements $CardsListLoadedCopyWith<$Res> {
  _$CardsListLoadedCopyWithImpl(this._self, this._then);

  final CardsListLoaded _self;
  final $Res Function(CardsListLoaded) _then;

/// Create a copy of CardsListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? availableTags = null,Object? availableBanks = null,Object? filters = null,Object? isRefreshing = null,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(CardsListLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<BankCard>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,availableTags: null == availableTags ? _self._availableTags : availableTags // ignore: cast_nullable_to_non_nullable
as List<String>,availableBanks: null == availableBanks ? _self._availableBanks : availableBanks // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as CardsListFilters,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of CardsListViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardsListFiltersCopyWith<$Res> get filters {
  
  return $CardsListFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

/// @nodoc


class CardsListError extends CardsListViewState {
  const CardsListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of CardsListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardsListErrorCopyWith<CardsListError> get copyWith => _$CardsListErrorCopyWithImpl<CardsListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'CardsListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $CardsListErrorCopyWith<$Res> implements $CardsListViewStateCopyWith<$Res> {
  factory $CardsListErrorCopyWith(CardsListError value, $Res Function(CardsListError) _then) = _$CardsListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$CardsListErrorCopyWithImpl<$Res>
    implements $CardsListErrorCopyWith<$Res> {
  _$CardsListErrorCopyWithImpl(this._self, this._then);

  final CardsListError _self;
  final $Res Function(CardsListError) _then;

/// Create a copy of CardsListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(CardsListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
