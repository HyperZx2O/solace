//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'google_o_auth_exchange_request.g.dart';

/// GoogleOAuthExchangeRequest
///
/// Properties:
/// * [code] 
@BuiltValue()
abstract class GoogleOAuthExchangeRequest implements Built<GoogleOAuthExchangeRequest, GoogleOAuthExchangeRequestBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  GoogleOAuthExchangeRequest._();

  factory GoogleOAuthExchangeRequest([void updates(GoogleOAuthExchangeRequestBuilder b)]) = _$GoogleOAuthExchangeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoogleOAuthExchangeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoogleOAuthExchangeRequest> get serializer => _$GoogleOAuthExchangeRequestSerializer();
}

class _$GoogleOAuthExchangeRequestSerializer implements PrimitiveSerializer<GoogleOAuthExchangeRequest> {
  @override
  final Iterable<Type> types = const [GoogleOAuthExchangeRequest, _$GoogleOAuthExchangeRequest];

  @override
  final String wireName = r'GoogleOAuthExchangeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoogleOAuthExchangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GoogleOAuthExchangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoogleOAuthExchangeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoogleOAuthExchangeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoogleOAuthExchangeRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

