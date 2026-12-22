import 'package:test/test.dart';
import 'package:solace_api/solace_api.dart';


/// tests for ChatApi
void main() {
  final instance = SolaceApi().getChatApi();

  group(ChatApi, () {
    //Future v1PatientChatConversationsGet() async
    test('test v1PatientChatConversationsGet', () async {
      // TODO
    });

    //Future v1PatientChatConversationsIdDelete(String id) async
    test('test v1PatientChatConversationsIdDelete', () async {
      // TODO
    });

    //Future v1PatientChatConversationsIdGet(String id) async
    test('test v1PatientChatConversationsIdGet', () async {
      // TODO
    });

    // Send a patient-only information/support chat message
    //
    //Future v1PatientChatMessagesPost(V1PatientChatMessagesPostRequest v1PatientChatMessagesPostRequest) async
    test('test v1PatientChatMessagesPost', () async {
      // TODO
    });

    //Future v1PatientChatSharingPost(V1PatientChatSharingPostRequest v1PatientChatSharingPostRequest) async
    test('test v1PatientChatSharingPost', () async {
      // TODO
    });

  });
}
