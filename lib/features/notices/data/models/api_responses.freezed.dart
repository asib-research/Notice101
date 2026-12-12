// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_responses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NoticesResponseDto {

@JsonKey(name: 'server_time') String get serverTime; List<NoticeDto> get notices;
/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesResponseDtoCopyWith<NoticesResponseDto> get copyWith => _$NoticesResponseDtoCopyWithImpl<NoticesResponseDto>(this as NoticesResponseDto, _$identity);

  /// Serializes this NoticesResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticesResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesResponseDto&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticesResponseDto;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as NoticesResponseDto;
  return 'NoticesResponseDto(serverTime: ${_this.serverTime}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $NoticesResponseDtoCopyWith<$Res>  {
  factory $NoticesResponseDtoCopyWith(NoticesResponseDto value, $Res Function(NoticesResponseDto) _then) = _$NoticesResponseDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'server_time') String serverTime, List<NoticeDto> notices
});




}
/// @nodoc
class _$NoticesResponseDtoCopyWithImpl<$Res>
    implements $NoticesResponseDtoCopyWith<$Res> {
  _$NoticesResponseDtoCopyWithImpl(this._self, this._then);

  final NoticesResponseDto _self;
  final $Res Function(NoticesResponseDto) _then;

/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(NoticesResponseDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as String,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesResponseDto].
extension NoticesResponseDtoPatterns on NoticesResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'server_time')  String serverTime,  List<NoticeDto> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'server_time')  String serverTime,  List<NoticeDto> notices)  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseDto():
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'server_time')  String serverTime,  List<NoticeDto> notices)?  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticesResponseDto implements NoticesResponseDto {
  const _NoticesResponseDto({@JsonKey(name: 'server_time') required this.serverTime, required  List<NoticeDto> notices}): _notices = notices;
  factory _NoticesResponseDto.fromJson(Map<String, dynamic> json) => _$NoticesResponseDtoFromJson(json);

@override@JsonKey(name: 'server_time') final  String serverTime;
 final  List<NoticeDto> _notices;
@override List<NoticeDto> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesResponseDtoCopyWith<_NoticesResponseDto> get copyWith => __$NoticesResponseDtoCopyWithImpl<_NoticesResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticesResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesResponseDto&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'NoticesResponseDto(serverTime: $serverTime, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$NoticesResponseDtoCopyWith<$Res> implements $NoticesResponseDtoCopyWith<$Res> {
  factory _$NoticesResponseDtoCopyWith(_NoticesResponseDto value, $Res Function(_NoticesResponseDto) _then) = __$NoticesResponseDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'server_time') String serverTime, List<NoticeDto> notices
});




}
/// @nodoc
class __$NoticesResponseDtoCopyWithImpl<$Res>
    implements _$NoticesResponseDtoCopyWith<$Res> {
  __$NoticesResponseDtoCopyWithImpl(this._self, this._then);

  final _NoticesResponseDto _self;
  final $Res Function(_NoticesResponseDto) _then;

/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(_NoticesResponseDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as String,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeDto>,
  ));
}


}


/// @nodoc
mixin _$NoticeReadResponseDto {

 String get id;@JsonKey(name: 'is_read') bool get isRead;
/// Create a copy of NoticeReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeReadResponseDtoCopyWith<NoticeReadResponseDto> get copyWith => _$NoticeReadResponseDtoCopyWithImpl<NoticeReadResponseDto>(this as NoticeReadResponseDto, _$identity);

  /// Serializes this NoticeReadResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticeReadResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeReadResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticeReadResponseDto;
  return Object.hash(runtimeType,_this.id,_this.isRead);
}

@override
String toString() {
  final _this = this as NoticeReadResponseDto;
  return 'NoticeReadResponseDto(id: ${_this.id}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $NoticeReadResponseDtoCopyWith<$Res>  {
  factory $NoticeReadResponseDtoCopyWith(NoticeReadResponseDto value, $Res Function(NoticeReadResponseDto) _then) = _$NoticeReadResponseDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'is_read') bool isRead
});




}
/// @nodoc
class _$NoticeReadResponseDtoCopyWithImpl<$Res>
    implements $NoticeReadResponseDtoCopyWith<$Res> {
  _$NoticeReadResponseDtoCopyWithImpl(this._self, this._then);

  final NoticeReadResponseDto _self;
  final $Res Function(NoticeReadResponseDto) _then;

/// Create a copy of NoticeReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? isRead = null,}) {
  return _then(NoticeReadResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeReadResponseDto].
extension NoticeReadResponseDtoPatterns on NoticeReadResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeReadResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeReadResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeReadResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _NoticeReadResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeReadResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeReadResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'is_read')  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeReadResponseDto() when $default != null:
return $default(_that.id,_that.isRead);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'is_read')  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _NoticeReadResponseDto():
return $default(_that.id,_that.isRead);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'is_read')  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _NoticeReadResponseDto() when $default != null:
return $default(_that.id,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticeReadResponseDto implements NoticeReadResponseDto {
  const _NoticeReadResponseDto({required this.id, @JsonKey(name: 'is_read') required this.isRead});
  factory _NoticeReadResponseDto.fromJson(Map<String, dynamic> json) => _$NoticeReadResponseDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'is_read') final  bool isRead;

/// Create a copy of NoticeReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeReadResponseDtoCopyWith<_NoticeReadResponseDto> get copyWith => __$NoticeReadResponseDtoCopyWithImpl<_NoticeReadResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticeReadResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeReadResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,isRead);
}

@override
String toString() {
    return 'NoticeReadResponseDto(id: $id, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$NoticeReadResponseDtoCopyWith<$Res> implements $NoticeReadResponseDtoCopyWith<$Res> {
  factory _$NoticeReadResponseDtoCopyWith(_NoticeReadResponseDto value, $Res Function(_NoticeReadResponseDto) _then) = __$NoticeReadResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'is_read') bool isRead
});




}
/// @nodoc
class __$NoticeReadResponseDtoCopyWithImpl<$Res>
    implements _$NoticeReadResponseDtoCopyWith<$Res> {
  __$NoticeReadResponseDtoCopyWithImpl(this._self, this._then);

  final _NoticeReadResponseDto _self;
  final $Res Function(_NoticeReadResponseDto) _then;

/// Create a copy of NoticeReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? isRead = null,}) {
  return _then(_NoticeReadResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NoticesReadAllResponseDto {

 int get updated;
/// Create a copy of NoticesReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesReadAllResponseDtoCopyWith<NoticesReadAllResponseDto> get copyWith => _$NoticesReadAllResponseDtoCopyWithImpl<NoticesReadAllResponseDto>(this as NoticesReadAllResponseDto, _$identity);

  /// Serializes this NoticesReadAllResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticesReadAllResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesReadAllResponseDto&&(identical(other.updated, _this.updated) || other.updated == _this.updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticesReadAllResponseDto;
  return Object.hash(runtimeType,_this.updated);
}

@override
String toString() {
  final _this = this as NoticesReadAllResponseDto;
  return 'NoticesReadAllResponseDto(updated: ${_this.updated})';
}


}

/// @nodoc
abstract mixin class $NoticesReadAllResponseDtoCopyWith<$Res>  {
  factory $NoticesReadAllResponseDtoCopyWith(NoticesReadAllResponseDto value, $Res Function(NoticesReadAllResponseDto) _then) = _$NoticesReadAllResponseDtoCopyWithImpl;
@useResult
$Res call({
 int updated
});




}
/// @nodoc
class _$NoticesReadAllResponseDtoCopyWithImpl<$Res>
    implements $NoticesReadAllResponseDtoCopyWith<$Res> {
  _$NoticesReadAllResponseDtoCopyWithImpl(this._self, this._then);

  final NoticesReadAllResponseDto _self;
  final $Res Function(NoticesReadAllResponseDto) _then;

/// Create a copy of NoticesReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? updated = null,}) {
  return _then(NoticesReadAllResponseDto(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesReadAllResponseDto].
extension NoticesReadAllResponseDtoPatterns on NoticesReadAllResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesReadAllResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesReadAllResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesReadAllResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int updated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto() when $default != null:
return $default(_that.updated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int updated)  $default,) {final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto():
return $default(_that.updated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int updated)?  $default,) {final _that = this;
switch (_that) {
case _NoticesReadAllResponseDto() when $default != null:
return $default(_that.updated);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticesReadAllResponseDto implements NoticesReadAllResponseDto {
  const _NoticesReadAllResponseDto({required this.updated});
  factory _NoticesReadAllResponseDto.fromJson(Map<String, dynamic> json) => _$NoticesReadAllResponseDtoFromJson(json);

@override final  int updated;

/// Create a copy of NoticesReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesReadAllResponseDtoCopyWith<_NoticesReadAllResponseDto> get copyWith => __$NoticesReadAllResponseDtoCopyWithImpl<_NoticesReadAllResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticesReadAllResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesReadAllResponseDto&&(identical(other.updated, updated) || other.updated == updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,updated);
}

@override
String toString() {
    return 'NoticesReadAllResponseDto(updated: $updated)';
}


}

/// @nodoc
abstract mixin class _$NoticesReadAllResponseDtoCopyWith<$Res> implements $NoticesReadAllResponseDtoCopyWith<$Res> {
  factory _$NoticesReadAllResponseDtoCopyWith(_NoticesReadAllResponseDto value, $Res Function(_NoticesReadAllResponseDto) _then) = __$NoticesReadAllResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int updated
});




}
/// @nodoc
class __$NoticesReadAllResponseDtoCopyWithImpl<$Res>
    implements _$NoticesReadAllResponseDtoCopyWith<$Res> {
  __$NoticesReadAllResponseDtoCopyWithImpl(this._self, this._then);

  final _NoticesReadAllResponseDto _self;
  final $Res Function(_NoticesReadAllResponseDto) _then;

/// Create a copy of NoticesReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? updated = null,}) {
  return _then(_NoticesReadAllResponseDto(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
