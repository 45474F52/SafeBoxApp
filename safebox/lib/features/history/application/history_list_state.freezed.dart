// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HistoryListViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryListViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HistoryListViewState()';
}


}

/// @nodoc
class $HistoryListViewStateCopyWith<$Res>  {
$HistoryListViewStateCopyWith(HistoryListViewState _, $Res Function(HistoryListViewState) __);
}


/// Adds pattern-matching-related methods to [HistoryListViewState].
extension HistoryListViewStatePatterns on HistoryListViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HistoryListLoading value)?  loading,TResult Function( HistoryListLoaded value)?  loaded,TResult Function( HistoryListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HistoryListLoading() when loading != null:
return loading(_that);case HistoryListLoaded() when loaded != null:
return loaded(_that);case HistoryListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HistoryListLoading value)  loading,required TResult Function( HistoryListLoaded value)  loaded,required TResult Function( HistoryListError value)  error,}){
final _that = this;
switch (_that) {
case HistoryListLoading():
return loading(_that);case HistoryListLoaded():
return loaded(_that);case HistoryListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HistoryListLoading value)?  loading,TResult? Function( HistoryListLoaded value)?  loaded,TResult? Function( HistoryListError value)?  error,}){
final _that = this;
switch (_that) {
case HistoryListLoading() when loading != null:
return loading(_that);case HistoryListLoaded() when loaded != null:
return loaded(_that);case HistoryListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<HistoryEntry> entries,  bool isRefreshing,  String? errorMessageKey,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult Function( String messageKey)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HistoryListLoading() when loading != null:
return loading();case HistoryListLoaded() when loaded != null:
return loaded(_that.entries,_that.isRefreshing,_that.errorMessageKey,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case HistoryListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<HistoryEntry> entries,  bool isRefreshing,  String? errorMessageKey,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)  loaded,required TResult Function( String messageKey)  error,}) {final _that = this;
switch (_that) {
case HistoryListLoading():
return loading();case HistoryListLoaded():
return loaded(_that.entries,_that.isRefreshing,_that.errorMessageKey,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case HistoryListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<HistoryEntry> entries,  bool isRefreshing,  String? errorMessageKey,  String? refreshErrorKey,  bool isSelectionMode,  Set<String> selectedIds)?  loaded,TResult? Function( String messageKey)?  error,}) {final _that = this;
switch (_that) {
case HistoryListLoading() when loading != null:
return loading();case HistoryListLoaded() when loaded != null:
return loaded(_that.entries,_that.isRefreshing,_that.errorMessageKey,_that.refreshErrorKey,_that.isSelectionMode,_that.selectedIds);case HistoryListError() when error != null:
return error(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class HistoryListLoading extends HistoryListViewState {
  const HistoryListLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HistoryListViewState.loading()';
}


}




/// @nodoc


class HistoryListLoaded extends HistoryListViewState {
  const HistoryListLoaded({required  List<HistoryEntry> entries, required this.isRefreshing, this.errorMessageKey, this.refreshErrorKey, this.isSelectionMode = false,  Set<String> selectedIds = const {}}): _entries = entries,_selectedIds = selectedIds,super._();
  

 final  List<HistoryEntry> _entries;
 List<HistoryEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  bool isRefreshing;
 final  String? errorMessageKey;
 final  String? refreshErrorKey;
@JsonKey() final  bool isSelectionMode;
 final  Set<String> _selectedIds;
@JsonKey() Set<String> get selectedIds {
  if (_selectedIds is EqualUnmodifiableSetView) return _selectedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedIds);
}


/// Create a copy of HistoryListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryListLoadedCopyWith<HistoryListLoaded> get copyWith => _$HistoryListLoadedCopyWithImpl<HistoryListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryListLoaded&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey)&&(identical(other.refreshErrorKey, refreshErrorKey) || other.refreshErrorKey == refreshErrorKey)&&(identical(other.isSelectionMode, isSelectionMode) || other.isSelectionMode == isSelectionMode)&&const DeepCollectionEquality().equals(other.selectedIds, _selectedIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),isRefreshing,errorMessageKey,refreshErrorKey,isSelectionMode,const DeepCollectionEquality().hash(_selectedIds));
}

@override
String toString() {
    return 'HistoryListViewState.loaded(entries: $entries, isRefreshing: $isRefreshing, errorMessageKey: $errorMessageKey, refreshErrorKey: $refreshErrorKey, isSelectionMode: $isSelectionMode, selectedIds: $selectedIds)';
}


}

/// @nodoc
abstract mixin class $HistoryListLoadedCopyWith<$Res> implements $HistoryListViewStateCopyWith<$Res> {
  factory $HistoryListLoadedCopyWith(HistoryListLoaded value, $Res Function(HistoryListLoaded) _then) = _$HistoryListLoadedCopyWithImpl;
@useResult
$Res call({
 List<HistoryEntry> entries, bool isRefreshing, String? errorMessageKey, String? refreshErrorKey, bool isSelectionMode, Set<String> selectedIds
});




}
/// @nodoc
class _$HistoryListLoadedCopyWithImpl<$Res>
    implements $HistoryListLoadedCopyWith<$Res> {
  _$HistoryListLoadedCopyWithImpl(this._self, this._then);

  final HistoryListLoaded _self;
  final $Res Function(HistoryListLoaded) _then;

/// Create a copy of HistoryListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? isRefreshing = null,Object? errorMessageKey = freezed,Object? refreshErrorKey = freezed,Object? isSelectionMode = null,Object? selectedIds = null,}) {
  return _then(HistoryListLoaded(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<HistoryEntry>,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,refreshErrorKey: freezed == refreshErrorKey ? _self.refreshErrorKey : refreshErrorKey // ignore: cast_nullable_to_non_nullable
as String?,isSelectionMode: null == isSelectionMode ? _self.isSelectionMode : isSelectionMode // ignore: cast_nullable_to_non_nullable
as bool,selectedIds: null == selectedIds ? _self._selectedIds : selectedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

/// @nodoc


class HistoryListError extends HistoryListViewState {
  const HistoryListError({required this.messageKey}): super._();
  

 final  String messageKey;

/// Create a copy of HistoryListViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryListErrorCopyWith<HistoryListError> get copyWith => _$HistoryListErrorCopyWithImpl<HistoryListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryListError&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'HistoryListViewState.error(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $HistoryListErrorCopyWith<$Res> implements $HistoryListViewStateCopyWith<$Res> {
  factory $HistoryListErrorCopyWith(HistoryListError value, $Res Function(HistoryListError) _then) = _$HistoryListErrorCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$HistoryListErrorCopyWithImpl<$Res>
    implements $HistoryListErrorCopyWith<$Res> {
  _$HistoryListErrorCopyWithImpl(this._self, this._then);

  final HistoryListError _self;
  final $Res Function(HistoryListError) _then;

/// Create a copy of HistoryListViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(HistoryListError(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
