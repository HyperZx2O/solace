import 'dart:convert';

import 'package:dio/dio.dart';

import 'queue_item.dart';
import 'sender.dart';

/// Real sender for queued writes. Uses the authenticated Dio instance so no
/// token is copied into the queue payload. No payload is ever logged.
class ApiSender implements Sender {
  ApiSender(this.dio);

  final Dio dio;

  @override
  Future<DateTime?> serverTime() async {
    try {
      final res = await dio.get<dynamic>('/health');
      final stamp = res.headers.value('date');
      return stamp == null ? null : DateTime.tryParse(stamp)?.toUtc();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<SendOutcome> send(QueueItem item) async {
    final body = jsonDecode(item.payload) as Map<String, dynamic>;
    try {
      switch (item.kind) {
        case 'consent':
          await dio.put<dynamic>(
            '/v1/consents/${body['item']}',
            data: <String, dynamic>{
              'granted': body['granted'],
              'appVersion': body['appVersion'],
            },
          );
          return SendOutcome.accepted;

        case 'survey_response':
          final lookup = await dio.get<dynamic>(
            '/v1/surveys/by-key/${body['instrument']}',
          );
          final data = lookup.data as Map<String, dynamic>;
          final survey = (data['data'] as Map<String, dynamic>)['id'] as String;
          final res = await dio.post<dynamic>(
            '/v1/surveys/$survey/responses',
            data: <String, dynamic>{
              'clientId': item.clientId,
              'clientCreatedAt': body['clientCreatedAt'],
              'responses': body['responses'],
            },
          );
          final payload = (res.data as Map<String, dynamic>)['data'];
          final duplicate = payload is Map && payload['duplicate'] == true;
          final responseId = payload is Map ? payload['id'] as String? : null;
          if (!duplicate && responseId != null) {
            await dio.post<dynamic>(
              '/v1/surveys/$survey/complete',
              data: <String, dynamic>{'responseId': responseId},
            );
          }
          return duplicate ? SendOutcome.duplicate : SendOutcome.accepted;

        case 'check_in':
          final checkInRes = await dio.post<dynamic>(
            '/v1/check-ins',
            data: <String, dynamic>{...body, 'clientId': item.clientId},
          );
          final checkInData = (checkInRes.data as Map<String, dynamic>)['data'];
          return checkInData is Map && checkInData['duplicate'] == true
              ? SendOutcome.duplicate
              : SendOutcome.accepted;

        case 'journal_entry':
          final journalRes = await dio.post<dynamic>(
            '/v1/journal/${body['kind'] ?? 'recovery'}/entries',
            // DTO whitelist: extra payload keys (kind, analysisAllowed)
            // are rejected with 400 by the API's validation pipe.
            data: <String, dynamic>{
              'clientId': item.clientId,
              'text': body['text'],
              'clientCreatedAt': body['clientCreatedAt'],
            },
          );
          final journalData = (journalRes.data as Map<String, dynamic>)['data'];
          return journalData is Map && journalData['duplicate'] == true
              ? SendOutcome.duplicate
              : SendOutcome.accepted;

        case 'safety_plan':
          final fields = (body['fields'] as Map).cast<String, dynamic>();
          await dio.put<dynamic>('/v1/safety-plan', data: fields);
          await dio.put<dynamic>(
            '/v1/safety-plan/sharing',
            data: <String, dynamic>{
              'sharedWithTherapist': body['sharedWithTherapist'] ?? false,
            },
          );
          return SendOutcome.accepted;

        default:
          // Unknown kind: permanent rejection, never retry forever.
          return SendOutcome.rejected;
      }
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        return SendOutcome.rejected;
      }
      rethrow;
    }
  }
}
