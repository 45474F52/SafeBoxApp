// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'identities_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IdentitiesListFilters {

 String get query; String? get selectedTag; bool get favoritesOnly; IdentitiesSortBy get sortBy; bool? get hasEmail; bool? get hasPhone;
/// Create a copy of IdentitiesListFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitiesListFiltersCopyWith<IdentitiesListFilters> get copyWith => _$IdentitiesListFiltersCopyWithImpl<IdentitiesListFilters>(this as IdentitiesListFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentitiesListFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesListFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.favoritesOnly, _this.favoritesOnly) || other.favoritesOnly == _this.favoritesOnly)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.hasEmail, _this.hasEmail) || other.hasEmail == _this.hasEmail)&&(identical(other.hasPhone, _this.hasPhone) || other.hasPhone == _this.hasPhone));
}


@override
int get hashCode {
  final _this = this as IdentitiesListFilters;
  return Object.hash(runtimeType,_this.query,_this.selectedTag,_this.favoritesOnly,_this.sortBy,_this.hasEmail,_this.hasPhone);
}

@override
String toString() {
  final _this = this as IdentitiesListFilters;
  return 'IdentitiesListFilters(query: ${_this.query}, selectedTag: ${_this.selectedTag}, favoritesOnly: ${_this.favoritesOnly}, sortBy: ${_this.sortBy}, hasEmail: ${_this.hasEmail}, hasPhone: ${_this.hasPhone})';
}


}

/// @nodoc
abstract mixin class $IdentitiesListFiltersCopyWith<$Res>  {
  factory $IdentitiesListFiltersCopyWith(IdentitiesListFilters value, $Res Function(IdentitiesListFilters) _then) = _$IdentitiesListFiltersCopyWithImpl;
@useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, IdentitiesSortBy sortBy, bool? hasEmail, bool? hasPhone
});




}
/// @nodoc
class _$IdentitiesListFiltersCopyWithImpl<$Res>
    implements $IdentitiesListFiltersCopyWith<$Res> {
  _$IdentitiesListFiltersCopyWithImpl(this._self, this._then);

  final IdentitiesListFilters _self;
  final $Res Function(IdentitiesListFilters) _then;

/// Create a copy of IdentitiesListFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? hasEmail = freezed,Object? hasPhone = freezed,}) {
  return _then(IdentitiesListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as IdentitiesSortBy,hasEmail: freezed == hasEmail ? _self.hasEmail : hasEmail // ignore: cast_nullable_to_non_nullable
as bool?,hasPhone: freezed == hasPhone ? _self.hasPhone : hasPhone // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [IdentitiesListFilters].
extension IdentitiesListFiltersPatterns on IdentitiesListFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentitiesListFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentitiesListFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentitiesListFilters value)  $default,){
final _that = this;
switch (_that) {
case _IdentitiesListFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentitiesListFilters value)?  $default,){
final _that = this;
switch (_that) {
case _IdentitiesListFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  IdentitiesSortBy sortBy,  bool? hasEmail,  bool? hasPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentitiesListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.hasEmail,_that.hasPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  IdentitiesSortBy sortBy,  bool? hasEmail,  bool? hasPhone)  $default,) {final _that = this;
switch (_that) {
case _IdentitiesListFilters():
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.hasEmail,_that.hasPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? selectedTag,  bool favoritesOnly,  IdentitiesSortBy sortBy,  bool? hasEmail,  bool? hasPhone)?  $default,) {final _that = this;
switch (_that) {
case _IdentitiesListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.hasEmail,_that.hasPhone);case _:
  return null;

}
}

}

/// @nodoc


class _IdentitiesListFilters implements IdentitiesListFilters {
  const _IdentitiesListFilters({this.query = '', this.selectedTag, this.favoritesOnly = false, this.sortBy = IdentitiesSortBy.updatedAtDesc, this.hasEmail, this.hasPhone});
  

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override@JsonKey() final  bool favoritesOnly;
@override@JsonKey() final  IdentitiesSortBy sortBy;
@override final  bool? hasEmail;
@override final  bool? hasPhone;

/// Create a copy of IdentitiesListFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentitiesListFiltersCopyWith<_IdentitiesListFilters> get copyWith => __$IdentitiesListFiltersCopyWithImpl<_IdentitiesListFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentitiesListFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.favoritesOnly, favoritesOnly) || other.favoritesOnly == favoritesOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.hasEmail, hasEmail) || other.hasEmail == hasEmail)&&(identical(other.hasPhone, hasPhone) || other.hasPhone == hasPhone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,selectedTag,favoritesOnly,sortBy,hasEmail,hasPhone);
}

@override
String toString() {
    return 'IdentitiesListFilters(query: $query, selectedTag: $selectedTag, favoritesOnly: $favoritesOnly, sortBy: $sortBy, hasEmail: $hasEmail, hasPhone: $hasPhone)';
}


}

/// @nodoc
abstract mixin class _$IdentitiesListFiltersCopyWith<$Res> implements $IdentitiesListFiltersCopyWith<$Res> {
  factory _$IdentitiesListFiltersCopyWith(_IdentitiesListFilters value, $Res Function(_IdentitiesListFilters) _then) = __$IdentitiesListFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, IdentitiesSortBy sortBy, bool? hasEmail, bool? hasPhone
});




}
/// @nodoc
class __$IdentitiesListFiltersCopyWithImpl<$Res>
    implements _$IdentitiesListFiltersCopyWith<$Res> {
  __$IdentitiesListFiltersCopyWithImpl(this._self, this._then);

  final _IdentitiesListFilters _self;
  final $Res Function(_IdentitiesListFilters) _then;

/// Create a copy of IdentitiesListFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? hasEmail = freezed,Object? hasPhone = freezed,}) {
  return _then(_IdentitiesListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as IdentitiesSortBy,hasEmail: freezed == hasEmail ? _self.hasEmail : hasEmail // ignore: cast_nullable_to_non_nullable
as bool?,hasPhone: freezed == hasPhone ? _self.hasPhone : hasPhone // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$IdentitiesListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IdentitiesListViewState()';
}


}

/// @nodoc
class $IdentitiesListViewStateCopyWith<$Res>  {
$IdentitiesListViewStateCopyWith(IdentitiesListViewState _, $Res Function(IdentitiesListViewState) __);
}


/// Adds pattern-matching-related methods to [IdentitiesListViewState].
extension IdentitiesListViewStatePatterns on IdentitiesListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( IdentitiesListLoading value)?  loading,TResult Function( IdentitiesListLoaded value)?  loaded,TResult Function( IdentitiesListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case IdentitiesListLoading() when loading != null:
return loading(_that);case IdentitiesListLoaded() when loaded != null:
return loaded(_that);case IdentitiesListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( IdentitiesListLoading value)  loading,required TResult Function( IdentitiesListLoaded value)  loaded,required TResult Function( IdentitiesListError value)  error,}){
final _that = this;
switch (_that) {
case IdentitiesListLoading():
return loading(_that);case IdentitiesListLoaded():
return loaded(_that);case IdentitiesListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( IdentitiesListLoading value)?  loading,TResult? Function( IdentitiesListLoaded value)?  loaded,TResult? Function( IdentitiesListError value)?  error,}){
final _that = this;
switch (_that) {
case IdentitiesListLoading() when loading != null:
return loading(_that);case IdentitiesListLoaded() when loaded != null:
return loaded(_that);case IdentitiesListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<Identity> items,  int totalCount,  List<String> availableTags,  IdentitiesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case IdentitiesListLoading() when loading != null:
return loading();case IdentitiesListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case IdentitiesListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<Identity> items,  int totalCount,  List<String> availableTags,  IdentitiesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case IdentitiesListLoading():
return loading();case IdentitiesListLoaded():
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case IdentitiesListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<Identity> items,  int totalCount,  List<String> availableTags,  IdentitiesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case IdentitiesListLoading() when loading != null:
return loading();case IdentitiesListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case IdentitiesListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class IdentitiesListLoading extends IdentitiesListViewState {
  const IdentitiesListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IdentitiesListViewState.loading()';
}


}




/// @nodoc


class IdentitiesListLoaded extends IdentitiesListViewState {
  const IdentitiesListLoaded({required  List<Identity> items, required this.totalCount, required  List<String> availableTags, required this.filters, required this.isRefreshing, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _items = items,_availableTags = availableTags,_selectedIds = selectedIds,super._();
  

 final  List<Identity> _items;
 List<Identity> get items {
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

 final  IdentitiesListFilters filters;
 final  bool isRefreshing;
/// Ошибка refresh: данные остаются (stale-while-revalidate).
 final  String? refreshErrorKey;
@JsonKey() final  bool isSelectionMode;
 final  Set<String> _selectedIds;
@JsonKey() Set<String> get selectedIds {
  if (_selectedIds is EqualUnmodifiableSetView) return _selectedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedIds);
}


/// Create a copy of IdentitiesListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitiesListLoadedCopyWith<IdentitiesListLoaded> get copyWith => _$IdentitiesListLoadedCopyWithImpl<IdentitiesListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesListLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.availableTags, _availableTags)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,const DeepCollectionEquality().hash(_availableTags),filters,isRefreshing,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'IdentitiesListViewState.loaded(items: $items, totalCount: $totalCount, availableTags: $availableTags, filters: $filters, isRefreshing: $isRefreshing, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $IdentitiesListLoadedCopyWith<$Res> implements $IdentitiesListViewStateCopyWith<$Res> {
  factory $IdentitiesListLoadedCopyWith(IdentitiesListLoaded value, $Res Function(IdentitiesListLoaded) _then) = _$IdentitiesListLoadedCopyWithImpl;
@useResult
$Res call({
 List<Identity> items, int totalCount, List<String> availableTags, IdentitiesListFilters filters, bool isRefreshing, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});


$IdentitiesListFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$IdentitiesListLoadedCopyWithImpl<$Res>
    implements $IdentitiesListLoadedCopyWith<$Res> {
  _$IdentitiesListLoadedCopyWithImpl(this._self, this._then);

  final IdentitiesListLoaded _self;
  final $Res Function(IdentitiesListLoaded) _then;

/// Create a copy of IdentitiesListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? availableTags = null,Object? filters = null,Object? isRefreshing = null,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(IdentitiesListLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Identity>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,availableTags: null == availableTags ? _self._availableTags : availableTags // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as IdentitiesListFilters,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of IdentitiesListViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentitiesListFiltersCopyWith<$Res> get filters {
  
  return $IdentitiesListFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

/// @nodoc


class IdentitiesListError extends IdentitiesListViewState {
  const IdentitiesListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of IdentitiesListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitiesListErrorCopyWith<IdentitiesListError> get copyWith => _$IdentitiesListErrorCopyWithImpl<IdentitiesListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'IdentitiesListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $IdentitiesListErrorCopyWith<$Res> implements $IdentitiesListViewStateCopyWith<$Res> {
  factory $IdentitiesListErrorCopyWith(IdentitiesListError value, $Res Function(IdentitiesListError) _then) = _$IdentitiesListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$IdentitiesListErrorCopyWithImpl<$Res>
    implements $IdentitiesListErrorCopyWith<$Res> {
  _$IdentitiesListErrorCopyWithImpl(this._self, this._then);

  final IdentitiesListError _self;
  final $Res Function(IdentitiesListError) _then;

/// Create a copy of IdentitiesListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(IdentitiesListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
