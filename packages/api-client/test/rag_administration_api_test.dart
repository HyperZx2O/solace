import 'package:test/test.dart';
import 'package:solace_api/solace_api.dart';


/// tests for RAGAdministrationApi
void main() {
  final instance = SolaceApi().getRAGAdministrationApi();

  group(RAGAdministrationApi, () {
    // Revoke an approved RAG source
    //
    //Future v1AdminRagSourcesIdDelete(String id) async
    test('test v1AdminRagSourcesIdDelete', () async {
      // TODO
    });

    // Add or update a clinician-approved RAG source
    //
    //Future v1AdminRagSourcesPost(V1AdminRagSourcesPostRequest v1AdminRagSourcesPostRequest) async
    test('test v1AdminRagSourcesPost', () async {
      // TODO
    });

  });
}
