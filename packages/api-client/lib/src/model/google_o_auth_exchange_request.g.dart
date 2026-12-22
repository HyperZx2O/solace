// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_o_auth_exchange_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoogleOAuthExchangeRequest extends GoogleOAuthExchangeRequest {
  @override
  final String code;

  factory _$GoogleOAuthExchangeRequest(
          [void Function(GoogleOAuthExchangeRequestBuilder)? updates]) =>
      (GoogleOAuthExchangeRequestBuilder()..update(updates))._build();

  _$GoogleOAuthExchangeRequest._({required this.code}) : super._();
  @override
  GoogleOAuthExchangeRequest rebuild(
          void Function(GoogleOAuthExchangeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoogleOAuthExchangeRequestBuilder toBuilder() =>
      GoogleOAuthExchangeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoogleOAuthExchangeRequest && code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoogleOAuthExchangeRequest')
          ..add('code', code))
        .toString();
  }
}

class GoogleOAuthExchangeRequestBuilder
    implements
        Builder<GoogleOAuthExchangeRequest, GoogleOAuthExchangeRequestBuilder> {
  _$GoogleOAuthExchangeRequest? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  GoogleOAuthExchangeRequestBuilder() {
    GoogleOAuthExchangeRequest._defaults(this);
  }

  GoogleOAuthExchangeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoogleOAuthExchangeRequest other) {
    _$v = other as _$GoogleOAuthExchangeRequest;
  }

  @override
  void update(void Function(GoogleOAuthExchangeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoogleOAuthExchangeRequest build() => _build();

  _$GoogleOAuthExchangeRequest _build() {
    final _$result = _$v ??
        _$GoogleOAuthExchangeRequest._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'GoogleOAuthExchangeRequest', 'code'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
