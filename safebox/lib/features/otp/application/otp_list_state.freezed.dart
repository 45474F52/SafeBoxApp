// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'otp_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OtpListFilters {

 String get query; String? get selectedTag; bool get favoritesOnly; OtpSortBy get sortBy; String? get selectedIssuer; OtpAlgorithm? get algorithm;
/// Create a copy of OtpListFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpListFiltersCopyWith<OtpListFilters> get copyWith => _$OtpListFiltersCopyWithImpl<OtpListFilters>(this as OtpListFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OtpListFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpListFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.favoritesOnly, _this.favoritesOnly) || other.favoritesOnly == _this.favoritesOnly)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.selectedIssuer, _this.selectedIssuer) || other.selectedIssuer == _this.selectedIssuer)&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm));
}


@override
int get hashCode {
  final _this = this as OtpListFilters;
  return Object.hash(runtimeType,_this.query,_this.selectedTag,_this.favoritesOnly,_this.sortBy,_this.selectedIssuer,_this.algorithm);
}

@override
String toString() {
  final _this = this as OtpListFilters;
  return 'OtpListFilters(query: ${_this.query}, selectedTag: ${_this.selectedTag}, favoritesOnly: ${_this.favoritesOnly}, sortBy: ${_this.sortBy}, selectedIssuer: ${_this.selectedIssuer}, algorithm: ${_this.algorithm})';
}


}

/// @nodoc
abstract mixin class $OtpListFiltersCopyWith<$Res>  {
  factory $OtpListFiltersCopyWith(OtpListFilters value, $Res Function(OtpListFilters) _then) = _$OtpListFiltersCopyWithImpl;
@useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, OtpSortBy sortBy, String? selectedIssuer, OtpAlgorithm? algorithm
});




}
/// @nodoc
class _$OtpListFiltersCopyWithImpl<$Res>
    implements $OtpListFiltersCopyWith<$Res> {
  _$OtpListFiltersCopyWithImpl(this._self, this._then);

  final OtpListFilters _self;
  final $Res Function(OtpListFilters) _then;

/// Create a copy of OtpListFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? selectedIssuer = freezed,Object? algorithm = freezed,}) {
  return _then(OtpListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as OtpSortBy,selectedIssuer: freezed == selectedIssuer ? _self.selectedIssuer : selectedIssuer // ignore: cast_nullable_to_non_nullable
as String?,algorithm: freezed == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm?,
  ));
}

}


/// Adds pattern-matching-related methods to [OtpListFilters].
extension OtpListFiltersPatterns on OtpListFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OtpListFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OtpListFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OtpListFilters value)  $default,){
final _that = this;
switch (_that) {
case _OtpListFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OtpListFilters value)?  $default,){
final _that = this;
switch (_that) {
case _OtpListFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  OtpSortBy sortBy,  String? selectedIssuer,  OtpAlgorithm? algorithm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OtpListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedIssuer,_that.algorithm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  OtpSortBy sortBy,  String? selectedIssuer,  OtpAlgorithm? algorithm)  $default,) {final _that = this;
switch (_that) {
case _OtpListFilters():
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedIssuer,_that.algorithm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? selectedTag,  bool favoritesOnly,  OtpSortBy sortBy,  String? selectedIssuer,  OtpAlgorithm? algorithm)?  $default,) {final _that = this;
switch (_that) {
case _OtpListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.selectedIssuer,_that.algorithm);case _:
  return null;

}
}

}

/// @nodoc


class _OtpListFilters implements OtpListFilters {
  const _OtpListFilters({this.query = '', this.selectedTag, this.favoritesOnly = false, this.sortBy = OtpSortBy.updatedAtDesc, this.selectedIssuer, this.algorithm});
  

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override@JsonKey() final  bool favoritesOnly;
@override@JsonKey() final  OtpSortBy sortBy;
@override final  String? selectedIssuer;
@override final  OtpAlgorithm? algorithm;

/// Create a copy of OtpListFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OtpListFiltersCopyWith<_OtpListFilters> get copyWith => __$OtpListFiltersCopyWithImpl<_OtpListFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OtpListFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.favoritesOnly, favoritesOnly) || other.favoritesOnly == favoritesOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.selectedIssuer, selectedIssuer) || other.selectedIssuer == selectedIssuer)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,selectedTag,favoritesOnly,sortBy,selectedIssuer,algorithm);
}

@override
String toString() {
    return 'OtpListFilters(query: $query, selectedTag: $selectedTag, favoritesOnly: $favoritesOnly, sortBy: $sortBy, selectedIssuer: $selectedIssuer, algorithm: $algorithm)';
}


}

/// @nodoc
abstract mixin class _$OtpListFiltersCopyWith<$Res> implements $OtpListFiltersCopyWith<$Res> {
  factory _$OtpListFiltersCopyWith(_OtpListFilters value, $Res Function(_OtpListFilters) _then) = __$OtpListFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, OtpSortBy sortBy, String? selectedIssuer, OtpAlgorithm? algorithm
});




}
/// @nodoc
class __$OtpListFiltersCopyWithImpl<$Res>
    implements _$OtpListFiltersCopyWith<$Res> {
  __$OtpListFiltersCopyWithImpl(this._self, this._then);

  final _OtpListFilters _self;
  final $Res Function(_OtpListFilters) _then;

/// Create a copy of OtpListFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? selectedIssuer = freezed,Object? algorithm = freezed,}) {
  return _then(_OtpListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as OtpSortBy,selectedIssuer: freezed == selectedIssuer ? _self.selectedIssuer : selectedIssuer // ignore: cast_nullable_to_non_nullable
as String?,algorithm: freezed == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm?,
  ));
}


}

/// @nodoc
mixin _$OtpListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OtpListViewState()';
}


}

/// @nodoc
class $OtpListViewStateCopyWith<$Res>  {
$OtpListViewStateCopyWith(OtpListViewState _, $Res Function(OtpListViewState) __);
}


/// Adds pattern-matching-related methods to [OtpListViewState].
extension OtpListViewStatePatterns on OtpListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OtpListLoading value)?  loading,TResult Function( OtpListLoaded value)?  loaded,TResult Function( OtpListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OtpListLoading() when loading != null:
return loading(_that);case OtpListLoaded() when loaded != null:
return loaded(_that);case OtpListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OtpListLoading value)  loading,required TResult Function( OtpListLoaded value)  loaded,required TResult Function( OtpListError value)  error,}){
final _that = this;
switch (_that) {
case OtpListLoading():
return loading(_that);case OtpListLoaded():
return loaded(_that);case OtpListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OtpListLoading value)?  loading,TResult? Function( OtpListLoaded value)?  loaded,TResult? Function( OtpListError value)?  error,}){
final _that = this;
switch (_that) {
case OtpListLoading() when loading != null:
return loading(_that);case OtpListLoaded() when loaded != null:
return loaded(_that);case OtpListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<OtpAccount> items,  int totalCount,  List<String> availableTags,  List<String> availableIssuers,  OtpListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OtpListLoading() when loading != null:
return loading();case OtpListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableIssuers,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case OtpListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<OtpAccount> items,  int totalCount,  List<String> availableTags,  List<String> availableIssuers,  OtpListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case OtpListLoading():
return loading();case OtpListLoaded():
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableIssuers,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case OtpListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<OtpAccount> items,  int totalCount,  List<String> availableTags,  List<String> availableIssuers,  OtpListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case OtpListLoading() when loading != null:
return loading();case OtpListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.availableIssuers,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case OtpListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class OtpListLoading extends OtpListViewState {
  const OtpListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OtpListViewState.loading()';
}


}




/// @nodoc


class OtpListLoaded extends OtpListViewState {
  const OtpListLoaded({required  List<OtpAccount> items, required this.totalCount, required  List<String> availableTags, required  List<String> availableIssuers, required this.filters, required this.isRefreshing, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _items = items,_availableTags = availableTags,_availableIssuers = availableIssuers,_selectedIds = selectedIds,super._();
  

 final  List<OtpAccount> _items;
 List<OtpAccount> get items {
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

 final  List<String> _availableIssuers;
 List<String> get availableIssuers {
  if (_availableIssuers is EqualUnmodifiableListView) return _availableIssuers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableIssuers);
}

 final  OtpListFilters filters;
 final  bool isRefreshing;
 final  String? refreshErrorKey;
@JsonKey() final  bool isSelectionMode;
 final  Set<String> _selectedIds;
@JsonKey() Set<String> get selectedIds {
  if (_selectedIds is EqualUnmodifiableSetView) return _selectedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedIds);
}


/// Create a copy of OtpListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpListLoadedCopyWith<OtpListLoaded> get copyWith => _$OtpListLoadedCopyWithImpl<OtpListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpListLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.availableTags, _availableTags)&&const DeepCollectionEquality().equals(other.availableIssuers, _availableIssuers)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,const DeepCollectionEquality().hash(_availableTags),const DeepCollectionEquality().hash(_availableIssuers),filters,isRefreshing,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'OtpListViewState.loaded(items: $items, totalCount: $totalCount, availableTags: $availableTags, availableIssuers: $availableIssuers, filters: $filters, isRefreshing: $isRefreshing, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $OtpListLoadedCopyWith<$Res> implements $OtpListViewStateCopyWith<$Res> {
  factory $OtpListLoadedCopyWith(OtpListLoaded value, $Res Function(OtpListLoaded) _then) = _$OtpListLoadedCopyWithImpl;
@useResult
$Res call({
 List<OtpAccount> items, int totalCount, List<String> availableTags, List<String> availableIssuers, OtpListFilters filters, bool isRefreshing, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});


$OtpListFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$OtpListLoadedCopyWithImpl<$Res>
    implements $OtpListLoadedCopyWith<$Res> {
  _$OtpListLoadedCopyWithImpl(this._self, this._then);

  final OtpListLoaded _self;
  final $Res Function(OtpListLoaded) _then;

/// Create a copy of OtpListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? availableTags = null,Object? availableIssuers = null,Object? filters = null,Object? isRefreshing = null,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(OtpListLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OtpAccount>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,availableTags: null == availableTags ? _self._availableTags : availableTags // ignore: cast_nullable_to_non_nullable
as List<String>,availableIssuers: null == availableIssuers ? _self._availableIssuers : availableIssuers // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as OtpListFilters,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of OtpListViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpListFiltersCopyWith<$Res> get filters {
  
  return $OtpListFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

/// @nodoc


class OtpListError extends OtpListViewState {
  const OtpListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of OtpListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpListErrorCopyWith<OtpListError> get copyWith => _$OtpListErrorCopyWithImpl<OtpListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'OtpListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $OtpListErrorCopyWith<$Res> implements $OtpListViewStateCopyWith<$Res> {
  factory $OtpListErrorCopyWith(OtpListError value, $Res Function(OtpListError) _then) = _$OtpListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$OtpListErrorCopyWithImpl<$Res>
    implements $OtpListErrorCopyWith<$Res> {
  _$OtpListErrorCopyWithImpl(this._self, this._then);

  final OtpListError _self;
  final $Res Function(OtpListError) _then;

/// Create a copy of OtpListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(OtpListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
