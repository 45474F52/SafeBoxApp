// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passwords_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordsListFilters {

 String get query; String? get selectedTag; bool get favoritesOnly; PasswordsSortBy get sortBy; DateTimeRange<DateTime>? get dateRange; PasswordsDateField get dateField; bool? get hasTotp; PasswordsStrengthFilter get strengthFilter;
/// Create a copy of PasswordsListFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordsListFiltersCopyWith<PasswordsListFilters> get copyWith => _$PasswordsListFiltersCopyWithImpl<PasswordsListFilters>(this as PasswordsListFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PasswordsListFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsListFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.favoritesOnly, _this.favoritesOnly) || other.favoritesOnly == _this.favoritesOnly)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.dateRange, _this.dateRange) || other.dateRange == _this.dateRange)&&(identical(other.dateField, _this.dateField) || other.dateField == _this.dateField)&&(identical(other.hasTotp, _this.hasTotp) || other.hasTotp == _this.hasTotp)&&(identical(other.strengthFilter, _this.strengthFilter) || other.strengthFilter == _this.strengthFilter));
}


@override
int get hashCode {
  final _this = this as PasswordsListFilters;
  return Object.hash(runtimeType,_this.query,_this.selectedTag,_this.favoritesOnly,_this.sortBy,_this.dateRange,_this.dateField,_this.hasTotp,_this.strengthFilter);
}

@override
String toString() {
  final _this = this as PasswordsListFilters;
  return 'PasswordsListFilters(query: ${_this.query}, selectedTag: ${_this.selectedTag}, favoritesOnly: ${_this.favoritesOnly}, sortBy: ${_this.sortBy}, dateRange: ${_this.dateRange}, dateField: ${_this.dateField}, hasTotp: ${_this.hasTotp}, strengthFilter: ${_this.strengthFilter})';
}


}

/// @nodoc
abstract mixin class $PasswordsListFiltersCopyWith<$Res>  {
  factory $PasswordsListFiltersCopyWith(PasswordsListFilters value, $Res Function(PasswordsListFilters) _then) = _$PasswordsListFiltersCopyWithImpl;
@useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, PasswordsSortBy sortBy, DateTimeRange<DateTime>? dateRange, PasswordsDateField dateField, bool? hasTotp, PasswordsStrengthFilter strengthFilter
});




}
/// @nodoc
class _$PasswordsListFiltersCopyWithImpl<$Res>
    implements $PasswordsListFiltersCopyWith<$Res> {
  _$PasswordsListFiltersCopyWithImpl(this._self, this._then);

  final PasswordsListFilters _self;
  final $Res Function(PasswordsListFilters) _then;

/// Create a copy of PasswordsListFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? dateRange = freezed,Object? dateField = null,Object? hasTotp = freezed,Object? strengthFilter = null,}) {
  return _then(PasswordsListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as PasswordsSortBy,dateRange: freezed == dateRange ? _self.dateRange : dateRange // ignore: cast_nullable_to_non_nullable
as DateTimeRange<DateTime>?,dateField: null == dateField ? _self.dateField : dateField // ignore: cast_nullable_to_non_nullable
as PasswordsDateField,hasTotp: freezed == hasTotp ? _self.hasTotp : hasTotp // ignore: cast_nullable_to_non_nullable
as bool?,strengthFilter: null == strengthFilter ? _self.strengthFilter : strengthFilter // ignore: cast_nullable_to_non_nullable
as PasswordsStrengthFilter,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordsListFilters].
extension PasswordsListFiltersPatterns on PasswordsListFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordsListFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordsListFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordsListFilters value)  $default,){
final _that = this;
switch (_that) {
case _PasswordsListFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordsListFilters value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordsListFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  PasswordsSortBy sortBy,  DateTimeRange<DateTime>? dateRange,  PasswordsDateField dateField,  bool? hasTotp,  PasswordsStrengthFilter strengthFilter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordsListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.dateRange,_that.dateField,_that.hasTotp,_that.strengthFilter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  PasswordsSortBy sortBy,  DateTimeRange<DateTime>? dateRange,  PasswordsDateField dateField,  bool? hasTotp,  PasswordsStrengthFilter strengthFilter)  $default,) {final _that = this;
switch (_that) {
case _PasswordsListFilters():
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.dateRange,_that.dateField,_that.hasTotp,_that.strengthFilter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? selectedTag,  bool favoritesOnly,  PasswordsSortBy sortBy,  DateTimeRange<DateTime>? dateRange,  PasswordsDateField dateField,  bool? hasTotp,  PasswordsStrengthFilter strengthFilter)?  $default,) {final _that = this;
switch (_that) {
case _PasswordsListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.dateRange,_that.dateField,_that.hasTotp,_that.strengthFilter);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordsListFilters implements PasswordsListFilters {
  const _PasswordsListFilters({this.query = '', this.selectedTag, this.favoritesOnly = false, this.sortBy = PasswordsSortBy.updatedAtDesc, this.dateRange, this.dateField = PasswordsDateField.createdAt, this.hasTotp, this.strengthFilter = PasswordsStrengthFilter.all});
  

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override@JsonKey() final  bool favoritesOnly;
@override@JsonKey() final  PasswordsSortBy sortBy;
@override final  DateTimeRange<DateTime>? dateRange;
@override@JsonKey() final  PasswordsDateField dateField;
@override final  bool? hasTotp;
@override@JsonKey() final  PasswordsStrengthFilter strengthFilter;

/// Create a copy of PasswordsListFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordsListFiltersCopyWith<_PasswordsListFilters> get copyWith => __$PasswordsListFiltersCopyWithImpl<_PasswordsListFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordsListFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.favoritesOnly, favoritesOnly) || other.favoritesOnly == favoritesOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.dateRange, dateRange) || other.dateRange == dateRange)&&(identical(other.dateField, dateField) || other.dateField == dateField)&&(identical(other.hasTotp, hasTotp) || other.hasTotp == hasTotp)&&(identical(other.strengthFilter, strengthFilter) || other.strengthFilter == strengthFilter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,selectedTag,favoritesOnly,sortBy,dateRange,dateField,hasTotp,strengthFilter);
}

@override
String toString() {
    return 'PasswordsListFilters(query: $query, selectedTag: $selectedTag, favoritesOnly: $favoritesOnly, sortBy: $sortBy, dateRange: $dateRange, dateField: $dateField, hasTotp: $hasTotp, strengthFilter: $strengthFilter)';
}


}

/// @nodoc
abstract mixin class _$PasswordsListFiltersCopyWith<$Res> implements $PasswordsListFiltersCopyWith<$Res> {
  factory _$PasswordsListFiltersCopyWith(_PasswordsListFilters value, $Res Function(_PasswordsListFilters) _then) = __$PasswordsListFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, PasswordsSortBy sortBy, DateTimeRange<DateTime>? dateRange, PasswordsDateField dateField, bool? hasTotp, PasswordsStrengthFilter strengthFilter
});




}
/// @nodoc
class __$PasswordsListFiltersCopyWithImpl<$Res>
    implements _$PasswordsListFiltersCopyWith<$Res> {
  __$PasswordsListFiltersCopyWithImpl(this._self, this._then);

  final _PasswordsListFilters _self;
  final $Res Function(_PasswordsListFilters) _then;

/// Create a copy of PasswordsListFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? dateRange = freezed,Object? dateField = null,Object? hasTotp = freezed,Object? strengthFilter = null,}) {
  return _then(_PasswordsListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as PasswordsSortBy,dateRange: freezed == dateRange ? _self.dateRange : dateRange // ignore: cast_nullable_to_non_nullable
as DateTimeRange<DateTime>?,dateField: null == dateField ? _self.dateField : dateField // ignore: cast_nullable_to_non_nullable
as PasswordsDateField,hasTotp: freezed == hasTotp ? _self.hasTotp : hasTotp // ignore: cast_nullable_to_non_nullable
as bool?,strengthFilter: null == strengthFilter ? _self.strengthFilter : strengthFilter // ignore: cast_nullable_to_non_nullable
as PasswordsStrengthFilter,
  ));
}


}

/// @nodoc
mixin _$PasswordsListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PasswordsListViewState()';
}


}

/// @nodoc
class $PasswordsListViewStateCopyWith<$Res>  {
$PasswordsListViewStateCopyWith(PasswordsListViewState _, $Res Function(PasswordsListViewState) __);
}


/// Adds pattern-matching-related methods to [PasswordsListViewState].
extension PasswordsListViewStatePatterns on PasswordsListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PasswordsListLoading value)?  loading,TResult Function( PasswordsListLoaded value)?  loaded,TResult Function( PasswordsListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PasswordsListLoading() when loading != null:
return loading(_that);case PasswordsListLoaded() when loaded != null:
return loaded(_that);case PasswordsListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PasswordsListLoading value)  loading,required TResult Function( PasswordsListLoaded value)  loaded,required TResult Function( PasswordsListError value)  error,}){
final _that = this;
switch (_that) {
case PasswordsListLoading():
return loading(_that);case PasswordsListLoaded():
return loaded(_that);case PasswordsListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PasswordsListLoading value)?  loading,TResult? Function( PasswordsListLoaded value)?  loaded,TResult? Function( PasswordsListError value)?  error,}){
final _that = this;
switch (_that) {
case PasswordsListLoading() when loading != null:
return loading(_that);case PasswordsListLoaded() when loaded != null:
return loaded(_that);case PasswordsListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<PasswordItem> items,  int totalCount,  List<String> availableTags,  PasswordsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PasswordsListLoading() when loading != null:
return loading();case PasswordsListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case PasswordsListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<PasswordItem> items,  int totalCount,  List<String> availableTags,  PasswordsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case PasswordsListLoading():
return loading();case PasswordsListLoaded():
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case PasswordsListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<PasswordItem> items,  int totalCount,  List<String> availableTags,  PasswordsListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case PasswordsListLoading() when loading != null:
return loading();case PasswordsListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case PasswordsListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class PasswordsListLoading extends PasswordsListViewState {
  const PasswordsListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PasswordsListViewState.loading()';
}


}




/// @nodoc


class PasswordsListLoaded extends PasswordsListViewState {
  const PasswordsListLoaded({required  List<PasswordItem> items, required this.totalCount, required  List<String> availableTags, required this.filters, required this.isRefreshing, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _items = items,_availableTags = availableTags,_selectedIds = selectedIds,super._();
  

 final  List<PasswordItem> _items;
 List<PasswordItem> get items {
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

 final  PasswordsListFilters filters;
 final  bool isRefreshing;
 final  String? refreshErrorKey;
@JsonKey() final  bool isSelectionMode;
 final  Set<String> _selectedIds;
@JsonKey() Set<String> get selectedIds {
  if (_selectedIds is EqualUnmodifiableSetView) return _selectedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedIds);
}


/// Create a copy of PasswordsListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordsListLoadedCopyWith<PasswordsListLoaded> get copyWith => _$PasswordsListLoadedCopyWithImpl<PasswordsListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsListLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.availableTags, _availableTags)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,const DeepCollectionEquality().hash(_availableTags),filters,isRefreshing,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'PasswordsListViewState.loaded(items: $items, totalCount: $totalCount, availableTags: $availableTags, filters: $filters, isRefreshing: $isRefreshing, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $PasswordsListLoadedCopyWith<$Res> implements $PasswordsListViewStateCopyWith<$Res> {
  factory $PasswordsListLoadedCopyWith(PasswordsListLoaded value, $Res Function(PasswordsListLoaded) _then) = _$PasswordsListLoadedCopyWithImpl;
@useResult
$Res call({
 List<PasswordItem> items, int totalCount, List<String> availableTags, PasswordsListFilters filters, bool isRefreshing, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});


$PasswordsListFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$PasswordsListLoadedCopyWithImpl<$Res>
    implements $PasswordsListLoadedCopyWith<$Res> {
  _$PasswordsListLoadedCopyWithImpl(this._self, this._then);

  final PasswordsListLoaded _self;
  final $Res Function(PasswordsListLoaded) _then;

/// Create a copy of PasswordsListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? availableTags = null,Object? filters = null,Object? isRefreshing = null,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(PasswordsListLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,availableTags: null == availableTags ? _self._availableTags : availableTags // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as PasswordsListFilters,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of PasswordsListViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordsListFiltersCopyWith<$Res> get filters {
  
  return $PasswordsListFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

/// @nodoc


class PasswordsListError extends PasswordsListViewState {
  const PasswordsListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of PasswordsListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordsListErrorCopyWith<PasswordsListError> get copyWith => _$PasswordsListErrorCopyWithImpl<PasswordsListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'PasswordsListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $PasswordsListErrorCopyWith<$Res> implements $PasswordsListViewStateCopyWith<$Res> {
  factory $PasswordsListErrorCopyWith(PasswordsListError value, $Res Function(PasswordsListError) _then) = _$PasswordsListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$PasswordsListErrorCopyWithImpl<$Res>
    implements $PasswordsListErrorCopyWith<$Res> {
  _$PasswordsListErrorCopyWithImpl(this._self, this._then);

  final PasswordsListError _self;
  final $Res Function(PasswordsListError) _then;

/// Create a copy of PasswordsListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(PasswordsListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
