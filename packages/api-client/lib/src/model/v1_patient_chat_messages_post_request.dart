//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'v1_patient_chat_messages_post_request.g.dart';

/// V1PatientChatMessagesPostRequest
///
/// Properties:
/// * [conversationId] 
/// * [text] 
@BuiltValue()
abstract class V1PatientChatMessagesPostRequest implements Built<V1PatientChatMessagesPostRequest, V1PatientChatMessagesPostRequestBuilder> {
  @BuiltValueField(wireName: r'conversationId')
  String? get conversationId;

  @BuiltValueField(wireName: r'text')
  String get text;

  V1PatientChatMessagesPostRequest._();

  factory V1PatientChatMessagesPostRequest([void updates(V1PatientChatMessagesPostRequestBuilder b)]) = _$V1PatientChatMessagesPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(V1PatientChatMessagesPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<V1PatientChatMessagesPostRequest> get serializer => _$V1PatientChatMessagesPostRequestSerializer();
}

class _$V1PatientChatMessagesPostRequestSerializer implements PrimitiveSerializer<V1PatientChatMessagesPostRequest> {
  @override
  final Iterable<Type> types = const [V1PatientChatMessagesPostRequest, _$V1PatientChatMessagesPostRequest];

  @override
  final String wireName = r'V1PatientChatMessagesPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    V1PatientChatMessagesPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.conversationId != null) {
      yield r'conversationId';
      yield serializers.serialize(
        object.conversationId,
        specifiedType: const FullType(String),
      );
    }
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    V1PatientChatMessagesPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required V1PatientChatMessagesPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'conversationId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.conversationId = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  V1PatientChatMessagesPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = V1PatientChatMessagesPostRequestBuilder();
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

