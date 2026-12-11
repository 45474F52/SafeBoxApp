// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notes_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotesListFilters {

 String get query; String? get selectedTag; bool get favoritesOnly; NotesSortBy get sortBy; bool get nonEmptyOnly; NotesLengthFilter get lengthFilter;
/// Create a copy of NotesListFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesListFiltersCopyWith<NotesListFilters> get copyWith => _$NotesListFiltersCopyWithImpl<NotesListFilters>(this as NotesListFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotesListFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesListFilters&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.favoritesOnly, _this.favoritesOnly) || other.favoritesOnly == _this.favoritesOnly)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.nonEmptyOnly, _this.nonEmptyOnly) || other.nonEmptyOnly == _this.nonEmptyOnly)&&(identical(other.lengthFilter, _this.lengthFilter) || other.lengthFilter == _this.lengthFilter));
}


@override
int get hashCode {
  final _this = this as NotesListFilters;
  return Object.hash(runtimeType,_this.query,_this.selectedTag,_this.favoritesOnly,_this.sortBy,_this.nonEmptyOnly,_this.lengthFilter);
}

@override
String toString() {
  final _this = this as NotesListFilters;
  return 'NotesListFilters(query: ${_this.query}, selectedTag: ${_this.selectedTag}, favoritesOnly: ${_this.favoritesOnly}, sortBy: ${_this.sortBy}, nonEmptyOnly: ${_this.nonEmptyOnly}, lengthFilter: ${_this.lengthFilter})';
}


}

/// @nodoc
abstract mixin class $NotesListFiltersCopyWith<$Res>  {
  factory $NotesListFiltersCopyWith(NotesListFilters value, $Res Function(NotesListFilters) _then) = _$NotesListFiltersCopyWithImpl;
@useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, NotesSortBy sortBy, bool nonEmptyOnly, NotesLengthFilter lengthFilter
});




}
/// @nodoc
class _$NotesListFiltersCopyWithImpl<$Res>
    implements $NotesListFiltersCopyWith<$Res> {
  _$NotesListFiltersCopyWithImpl(this._self, this._then);

  final NotesListFilters _self;
  final $Res Function(NotesListFilters) _then;

/// Create a copy of NotesListFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? nonEmptyOnly = null,Object? lengthFilter = null,}) {
  return _then(NotesListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as NotesSortBy,nonEmptyOnly: null == nonEmptyOnly ? _self.nonEmptyOnly : nonEmptyOnly // ignore: cast_nullable_to_non_nullable
as bool,lengthFilter: null == lengthFilter ? _self.lengthFilter : lengthFilter // ignore: cast_nullable_to_non_nullable
as NotesLengthFilter,
  ));
}

}


/// Adds pattern-matching-related methods to [NotesListFilters].
extension NotesListFiltersPatterns on NotesListFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotesListFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotesListFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotesListFilters value)  $default,){
final _that = this;
switch (_that) {
case _NotesListFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotesListFilters value)?  $default,){
final _that = this;
switch (_that) {
case _NotesListFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  NotesSortBy sortBy,  bool nonEmptyOnly,  NotesLengthFilter lengthFilter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotesListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.nonEmptyOnly,_that.lengthFilter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? selectedTag,  bool favoritesOnly,  NotesSortBy sortBy,  bool nonEmptyOnly,  NotesLengthFilter lengthFilter)  $default,) {final _that = this;
switch (_that) {
case _NotesListFilters():
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.nonEmptyOnly,_that.lengthFilter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? selectedTag,  bool favoritesOnly,  NotesSortBy sortBy,  bool nonEmptyOnly,  NotesLengthFilter lengthFilter)?  $default,) {final _that = this;
switch (_that) {
case _NotesListFilters() when $default != null:
return $default(_that.query,_that.selectedTag,_that.favoritesOnly,_that.sortBy,_that.nonEmptyOnly,_that.lengthFilter);case _:
  return null;

}
}

}

/// @nodoc


class _NotesListFilters implements NotesListFilters {
  const _NotesListFilters({this.query = '', this.selectedTag, this.favoritesOnly = false, this.sortBy = NotesSortBy.updatedAtDesc, this.nonEmptyOnly = false, this.lengthFilter = NotesLengthFilter.all});
  

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override@JsonKey() final  bool favoritesOnly;
@override@JsonKey() final  NotesSortBy sortBy;
@override@JsonKey() final  bool nonEmptyOnly;
@override@JsonKey() final  NotesLengthFilter lengthFilter;

/// Create a copy of NotesListFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotesListFiltersCopyWith<_NotesListFilters> get copyWith => __$NotesListFiltersCopyWithImpl<_NotesListFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotesListFilters&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.favoritesOnly, favoritesOnly) || other.favoritesOnly == favoritesOnly)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.nonEmptyOnly, nonEmptyOnly) || other.nonEmptyOnly == nonEmptyOnly)&&(identical(other.lengthFilter, lengthFilter) || other.lengthFilter == lengthFilter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,selectedTag,favoritesOnly,sortBy,nonEmptyOnly,lengthFilter);
}

@override
String toString() {
    return 'NotesListFilters(query: $query, selectedTag: $selectedTag, favoritesOnly: $favoritesOnly, sortBy: $sortBy, nonEmptyOnly: $nonEmptyOnly, lengthFilter: $lengthFilter)';
}


}

/// @nodoc
abstract mixin class _$NotesListFiltersCopyWith<$Res> implements $NotesListFiltersCopyWith<$Res> {
  factory _$NotesListFiltersCopyWith(_NotesListFilters value, $Res Function(_NotesListFilters) _then) = __$NotesListFiltersCopyWithImpl;
@override @useResult
$Res call({
 String query, String? selectedTag, bool favoritesOnly, NotesSortBy sortBy, bool nonEmptyOnly, NotesLengthFilter lengthFilter
});




}
/// @nodoc
class __$NotesListFiltersCopyWithImpl<$Res>
    implements _$NotesListFiltersCopyWith<$Res> {
  __$NotesListFiltersCopyWithImpl(this._self, this._then);

  final _NotesListFilters _self;
  final $Res Function(_NotesListFilters) _then;

/// Create a copy of NotesListFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? selectedTag = freezed,Object? favoritesOnly = null,Object? sortBy = null,Object? nonEmptyOnly = null,Object? lengthFilter = null,}) {
  return _then(_NotesListFilters(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,favoritesOnly: null == favoritesOnly ? _self.favoritesOnly : favoritesOnly // ignore: cast_nullable_to_non_nullable
as bool,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as NotesSortBy,nonEmptyOnly: null == nonEmptyOnly ? _self.nonEmptyOnly : nonEmptyOnly // ignore: cast_nullable_to_non_nullable
as bool,lengthFilter: null == lengthFilter ? _self.lengthFilter : lengthFilter // ignore: cast_nullable_to_non_nullable
as NotesLengthFilter,
  ));
}


}

/// @nodoc
mixin _$NotesListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotesListViewState()';
}


}

/// @nodoc
class $NotesListViewStateCopyWith<$Res>  {
$NotesListViewStateCopyWith(NotesListViewState _, $Res Function(NotesListViewState) __);
}


/// Adds pattern-matching-related methods to [NotesListViewState].
extension NotesListViewStatePatterns on NotesListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotesListLoading value)?  loading,TResult Function( NotesListLoaded value)?  loaded,TResult Function( NotesListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotesListLoading() when loading != null:
return loading(_that);case NotesListLoaded() when loaded != null:
return loaded(_that);case NotesListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotesListLoading value)  loading,required TResult Function( NotesListLoaded value)  loaded,required TResult Function( NotesListError value)  error,}){
final _that = this;
switch (_that) {
case NotesListLoading():
return loading(_that);case NotesListLoaded():
return loaded(_that);case NotesListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotesListLoading value)?  loading,TResult? Function( NotesListLoaded value)?  loaded,TResult? Function( NotesListError value)?  error,}){
final _that = this;
switch (_that) {
case NotesListLoading() when loading != null:
return loading(_that);case NotesListLoaded() when loaded != null:
return loaded(_that);case NotesListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<SecureNote> items,  int totalCount,  List<String> availableTags,  NotesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotesListLoading() when loading != null:
return loading();case NotesListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case NotesListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<SecureNote> items,  int totalCount,  List<String> availableTags,  NotesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case NotesListLoading():
return loading();case NotesListLoaded():
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case NotesListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<SecureNote> items,  int totalCount,  List<String> availableTags,  NotesListFilters filters,  bool isRefreshing,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case NotesListLoading() when loading != null:
return loading();case NotesListLoaded() when loaded != null:
return loaded(_that.items,_that.totalCount,_that.availableTags,_that.filters,_that.isRefreshing,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case NotesListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class NotesListLoading extends NotesListViewState {
  const NotesListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotesListViewState.loading()';
}


}




/// @nodoc


class NotesListLoaded extends NotesListViewState {
  const NotesListLoaded({required  List<SecureNote> items, required this.totalCount, required  List<String> availableTags, required this.filters, required this.isRefreshing, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _items = items,_availableTags = availableTags,_selectedIds = selectedIds,super._();
  

 final  List<SecureNote> _items;
 List<SecureNote> get items {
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

 final  NotesListFilters filters;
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


/// Create a copy of NotesListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesListLoadedCopyWith<NotesListLoaded> get copyWith => _$NotesListLoadedCopyWithImpl<NotesListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesListLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.availableTags, _availableTags)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,const DeepCollectionEquality().hash(_availableTags),filters,isRefreshing,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'NotesListViewState.loaded(items: $items, totalCount: $totalCount, availableTags: $availableTags, filters: $filters, isRefreshing: $isRefreshing, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $NotesListLoadedCopyWith<$Res> implements $NotesListViewStateCopyWith<$Res> {
  factory $NotesListLoadedCopyWith(NotesListLoaded value, $Res Function(NotesListLoaded) _then) = _$NotesListLoadedCopyWithImpl;
@useResult
$Res call({
 List<SecureNote> items, int totalCount, List<String> availableTags, NotesListFilters filters, bool isRefreshing, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});


$NotesListFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$NotesListLoadedCopyWithImpl<$Res>
    implements $NotesListLoadedCopyWith<$Res> {
  _$NotesListLoadedCopyWithImpl(this._self, this._then);

  final NotesListLoaded _self;
  final $Res Function(NotesListLoaded) _then;

/// Create a copy of NotesListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? availableTags = null,Object? filters = null,Object? isRefreshing = null,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(NotesListLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SecureNote>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,availableTags: null == availableTags ? _self._availableTags : availableTags // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as NotesListFilters,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of NotesListViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesListFiltersCopyWith<$Res> get filters {
  
  return $NotesListFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

/// @nodoc


class NotesListError extends NotesListViewState {
  const NotesListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of NotesListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesListErrorCopyWith<NotesListError> get copyWith => _$NotesListErrorCopyWithImpl<NotesListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'NotesListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $NotesListErrorCopyWith<$Res> implements $NotesListViewStateCopyWith<$Res> {
  factory $NotesListErrorCopyWith(NotesListError value, $Res Function(NotesListError) _then) = _$NotesListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$NotesListErrorCopyWithImpl<$Res>
    implements $NotesListErrorCopyWith<$Res> {
  _$NotesListErrorCopyWithImpl(this._self, this._then);

  final NotesListError _self;
  final $Res Function(NotesListError) _then;

/// Create a copy of NotesListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(NotesListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
