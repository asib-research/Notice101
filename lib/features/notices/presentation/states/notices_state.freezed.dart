// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesUiState {

 NoticesStatus get status; List<Notice> get notices; Failure? get loadFailure; bool get hasLoaded; NoticeFilter get filter;/// BF01 category dimension — null means "All categories". Independent of
/// [filter] (read-status); preserved across refresh/locale/theme.
 NoticeCategory? get selectedCategory; Set<String> get expandedIds; Set<String> get temporarilyVisibleIds; Set<String> get pendingOps; List<SaveFailureInfo> get saveFailures;/// BF02 undo offers — one token per accepted swipe/button toggle, consumed
/// once by the UI layer via `consumeUndoToken` (same FIFO pattern as
/// [saveFailures]).
 List<UndoInfo> get undoTokens;
/// Create a copy of NoticesUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesUiStateCopyWith<NoticesUiState> get copyWith => _$NoticesUiStateCopyWithImpl<NoticesUiState>(this as NoticesUiState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesUiState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesUiState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.hasLoaded, _this.hasLoaded) || other.hasLoaded == _this.hasLoaded)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.selectedCategory, _this.selectedCategory) || other.selectedCategory == _this.selectedCategory)&&const DeepCollectionEquality().equals(other.expandedIds, _this.expandedIds)&&const DeepCollectionEquality().equals(other.temporarilyVisibleIds, _this.temporarilyVisibleIds)&&const DeepCollectionEquality().equals(other.pendingOps, _this.pendingOps)&&const DeepCollectionEquality().equals(other.saveFailures, _this.saveFailures)&&const DeepCollectionEquality().equals(other.undoTokens, _this.undoTokens));
}


@override
int get hashCode {
  final _this = this as NoticesUiState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.notices),_this.loadFailure,_this.hasLoaded,_this.filter,_this.selectedCategory,const DeepCollectionEquality().hash(_this.expandedIds),const DeepCollectionEquality().hash(_this.temporarilyVisibleIds),const DeepCollectionEquality().hash(_this.pendingOps),const DeepCollectionEquality().hash(_this.saveFailures),const DeepCollectionEquality().hash(_this.undoTokens));
}

@override
String toString() {
  final _this = this as NoticesUiState;
  return 'NoticesUiState(status: ${_this.status}, notices: ${_this.notices}, loadFailure: ${_this.loadFailure}, hasLoaded: ${_this.hasLoaded}, filter: ${_this.filter}, selectedCategory: ${_this.selectedCategory}, expandedIds: ${_this.expandedIds}, temporarilyVisibleIds: ${_this.temporarilyVisibleIds}, pendingOps: ${_this.pendingOps}, saveFailures: ${_this.saveFailures}, undoTokens: ${_this.undoTokens})';
}


}

/// @nodoc
abstract mixin class $NoticesUiStateCopyWith<$Res>  {
  factory $NoticesUiStateCopyWith(NoticesUiState value, $Res Function(NoticesUiState) _then) = _$NoticesUiStateCopyWithImpl;
@useResult
$Res call({
 NoticesStatus status, List<Notice> notices, Failure? loadFailure, bool hasLoaded, NoticeFilter filter, NoticeCategory? selectedCategory, Set<String> expandedIds, Set<String> temporarilyVisibleIds, Set<String> pendingOps, List<SaveFailureInfo> saveFailures, List<UndoInfo> undoTokens
});




}
/// @nodoc
class _$NoticesUiStateCopyWithImpl<$Res>
    implements $NoticesUiStateCopyWith<$Res> {
  _$NoticesUiStateCopyWithImpl(this._self, this._then);

  final NoticesUiState _self;
  final $Res Function(NoticesUiState) _then;

/// Create a copy of NoticesUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? notices = null,Object? loadFailure = freezed,Object? hasLoaded = null,Object? filter = null,Object? selectedCategory = freezed,Object? expandedIds = null,Object? temporarilyVisibleIds = null,Object? pendingOps = null,Object? saveFailures = null,Object? undoTokens = null,}) {
  return _then(NoticesUiState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoticesStatus,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,hasLoaded: null == hasLoaded ? _self.hasLoaded : hasLoaded // ignore: cast_nullable_to_non_nullable
as bool,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedIds: null == expandedIds ? _self.expandedIds : expandedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,temporarilyVisibleIds: null == temporarilyVisibleIds ? _self.temporarilyVisibleIds : temporarilyVisibleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingOps: null == pendingOps ? _self.pendingOps : pendingOps // ignore: cast_nullable_to_non_nullable
as Set<String>,saveFailures: null == saveFailures ? _self.saveFailures : saveFailures // ignore: cast_nullable_to_non_nullable
as List<SaveFailureInfo>,undoTokens: null == undoTokens ? _self.undoTokens : undoTokens // ignore: cast_nullable_to_non_nullable
as List<UndoInfo>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesUiState].
extension NoticesUiStatePatterns on NoticesUiState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesUiState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesUiState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesUiState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesUiState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesUiState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesUiState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticesStatus status,  List<Notice> notices,  Failure? loadFailure,  bool hasLoaded,  NoticeFilter filter,  NoticeCategory? selectedCategory,  Set<String> expandedIds,  Set<String> temporarilyVisibleIds,  Set<String> pendingOps,  List<SaveFailureInfo> saveFailures,  List<UndoInfo> undoTokens)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesUiState() when $default != null:
return $default(_that.status,_that.notices,_that.loadFailure,_that.hasLoaded,_that.filter,_that.selectedCategory,_that.expandedIds,_that.temporarilyVisibleIds,_that.pendingOps,_that.saveFailures,_that.undoTokens);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticesStatus status,  List<Notice> notices,  Failure? loadFailure,  bool hasLoaded,  NoticeFilter filter,  NoticeCategory? selectedCategory,  Set<String> expandedIds,  Set<String> temporarilyVisibleIds,  Set<String> pendingOps,  List<SaveFailureInfo> saveFailures,  List<UndoInfo> undoTokens)  $default,) {final _that = this;
switch (_that) {
case _NoticesUiState():
return $default(_that.status,_that.notices,_that.loadFailure,_that.hasLoaded,_that.filter,_that.selectedCategory,_that.expandedIds,_that.temporarilyVisibleIds,_that.pendingOps,_that.saveFailures,_that.undoTokens);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticesStatus status,  List<Notice> notices,  Failure? loadFailure,  bool hasLoaded,  NoticeFilter filter,  NoticeCategory? selectedCategory,  Set<String> expandedIds,  Set<String> temporarilyVisibleIds,  Set<String> pendingOps,  List<SaveFailureInfo> saveFailures,  List<UndoInfo> undoTokens)?  $default,) {final _that = this;
switch (_that) {
case _NoticesUiState() when $default != null:
return $default(_that.status,_that.notices,_that.loadFailure,_that.hasLoaded,_that.filter,_that.selectedCategory,_that.expandedIds,_that.temporarilyVisibleIds,_that.pendingOps,_that.saveFailures,_that.undoTokens);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesUiState extends NoticesUiState {
  const _NoticesUiState({this.status = NoticesStatus.loading,  List<Notice> notices = const <Notice>[], this.loadFailure, this.hasLoaded = false, this.filter = const FilterAll(), this.selectedCategory,  Set<String> expandedIds = const <String>{},  Set<String> temporarilyVisibleIds = const <String>{},  Set<String> pendingOps = const <String>{},  List<SaveFailureInfo> saveFailures = const <SaveFailureInfo>[],  List<UndoInfo> undoTokens = const <UndoInfo>[]}): _notices = notices,_expandedIds = expandedIds,_temporarilyVisibleIds = temporarilyVisibleIds,_pendingOps = pendingOps,_saveFailures = saveFailures,_undoTokens = undoTokens,super._();
  

@override@JsonKey() final  NoticesStatus status;
 final  List<Notice> _notices;
@override@JsonKey() List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override final  Failure? loadFailure;
@override@JsonKey() final  bool hasLoaded;
@override@JsonKey() final  NoticeFilter filter;
/// BF01 category dimension — null means "All categories". Independent of
/// [filter] (read-status); preserved across refresh/locale/theme.
@override final  NoticeCategory? selectedCategory;
 final  Set<String> _expandedIds;
@override@JsonKey() Set<String> get expandedIds {
  if (_expandedIds is EqualUnmodifiableSetView) return _expandedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_expandedIds);
}

 final  Set<String> _temporarilyVisibleIds;
@override@JsonKey() Set<String> get temporarilyVisibleIds {
  if (_temporarilyVisibleIds is EqualUnmodifiableSetView) return _temporarilyVisibleIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_temporarilyVisibleIds);
}

 final  Set<String> _pendingOps;
@override@JsonKey() Set<String> get pendingOps {
  if (_pendingOps is EqualUnmodifiableSetView) return _pendingOps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingOps);
}

 final  List<SaveFailureInfo> _saveFailures;
@override@JsonKey() List<SaveFailureInfo> get saveFailures {
  if (_saveFailures is EqualUnmodifiableListView) return _saveFailures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_saveFailures);
}

/// BF02 undo offers — one token per accepted swipe/button toggle, consumed
/// once by the UI layer via `consumeUndoToken` (same FIFO pattern as
/// [saveFailures]).
 final  List<UndoInfo> _undoTokens;
/// BF02 undo offers — one token per accepted swipe/button toggle, consumed
/// once by the UI layer via `consumeUndoToken` (same FIFO pattern as
/// [saveFailures]).
@override@JsonKey() List<UndoInfo> get undoTokens {
  if (_undoTokens is EqualUnmodifiableListView) return _undoTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undoTokens);
}


/// Create a copy of NoticesUiState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesUiStateCopyWith<_NoticesUiState> get copyWith => __$NoticesUiStateCopyWithImpl<_NoticesUiState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesUiState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.hasLoaded, hasLoaded) || other.hasLoaded == hasLoaded)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&const DeepCollectionEquality().equals(other.expandedIds, _expandedIds)&&const DeepCollectionEquality().equals(other.temporarilyVisibleIds, _temporarilyVisibleIds)&&const DeepCollectionEquality().equals(other.pendingOps, _pendingOps)&&const DeepCollectionEquality().equals(other.saveFailures, _saveFailures)&&const DeepCollectionEquality().equals(other.undoTokens, _undoTokens));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_notices),loadFailure,hasLoaded,filter,selectedCategory,const DeepCollectionEquality().hash(_expandedIds),const DeepCollectionEquality().hash(_temporarilyVisibleIds),const DeepCollectionEquality().hash(_pendingOps),const DeepCollectionEquality().hash(_saveFailures),const DeepCollectionEquality().hash(_undoTokens));
}

@override
String toString() {
    return 'NoticesUiState(status: $status, notices: $notices, loadFailure: $loadFailure, hasLoaded: $hasLoaded, filter: $filter, selectedCategory: $selectedCategory, expandedIds: $expandedIds, temporarilyVisibleIds: $temporarilyVisibleIds, pendingOps: $pendingOps, saveFailures: $saveFailures, undoTokens: $undoTokens)';
}


}

/// @nodoc
abstract mixin class _$NoticesUiStateCopyWith<$Res> implements $NoticesUiStateCopyWith<$Res> {
  factory _$NoticesUiStateCopyWith(_NoticesUiState value, $Res Function(_NoticesUiState) _then) = __$NoticesUiStateCopyWithImpl;
@override @useResult
$Res call({
 NoticesStatus status, List<Notice> notices, Failure? loadFailure, bool hasLoaded, NoticeFilter filter, NoticeCategory? selectedCategory, Set<String> expandedIds, Set<String> temporarilyVisibleIds, Set<String> pendingOps, List<SaveFailureInfo> saveFailures, List<UndoInfo> undoTokens
});




}
/// @nodoc
class __$NoticesUiStateCopyWithImpl<$Res>
    implements _$NoticesUiStateCopyWith<$Res> {
  __$NoticesUiStateCopyWithImpl(this._self, this._then);

  final _NoticesUiState _self;
  final $Res Function(_NoticesUiState) _then;

/// Create a copy of NoticesUiState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? notices = null,Object? loadFailure = freezed,Object? hasLoaded = null,Object? filter = null,Object? selectedCategory = freezed,Object? expandedIds = null,Object? temporarilyVisibleIds = null,Object? pendingOps = null,Object? saveFailures = null,Object? undoTokens = null,}) {
  return _then(_NoticesUiState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoticesStatus,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,hasLoaded: null == hasLoaded ? _self.hasLoaded : hasLoaded // ignore: cast_nullable_to_non_nullable
as bool,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,expandedIds: null == expandedIds ? _self._expandedIds : expandedIds // ignore: cast_nullable_to_non_nullable
as Set<String>,temporarilyVisibleIds: null == temporarilyVisibleIds ? _self._temporarilyVisibleIds : temporarilyVisibleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingOps: null == pendingOps ? _self._pendingOps : pendingOps // ignore: cast_nullable_to_non_nullable
as Set<String>,saveFailures: null == saveFailures ? _self._saveFailures : saveFailures // ignore: cast_nullable_to_non_nullable
as List<SaveFailureInfo>,undoTokens: null == undoTokens ? _self._undoTokens : undoTokens // ignore: cast_nullable_to_non_nullable
as List<UndoInfo>,
  ));
}


}

// dart format on
