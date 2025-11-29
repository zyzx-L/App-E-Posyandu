import 'package:supabase_flutter/supabase_flutter.dart';

class AntrianController {
  final SupabaseClient _supabase = Supabase.instance.client;

  final String _dummyPosyanduId = 'e2b3c4d5-e6f7-8a9b-c0d1-e2f3a4b5c6d7';
  Stream<Map<String, dynamic>> queueStatusStream(String childId) {
    final childQueueStream = _supabase
        .from('queues')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('created_at', ascending: false)
        .limit(1)
        .map((data) => data.isNotEmpty ? data.first : null);

    final globalQueueStream = _supabase
        .from('queue_settings')
        .stream(primaryKey: ['posyandu_id'])
        .eq('posyandu_id', _dummyPosyanduId)
        .limit(1)
        .map((data) => data.isNotEmpty ? data.first : null);

    return globalQueueStream.asyncMap((globalData) async {
      final userQueue = await childQueueStream.first;

      final currentQueueNumber =
          globalData?['current_queue_number'] as String? ?? 'N/A';

      final userQueueNumber = userQueue?['queue_number'] as String?;
      final userQueueId = userQueue?['id'];

      int remaining = 0;
      if (userQueueNumber != null && currentQueueNumber != 'N/A') {
        final userNum = int.tryParse(userQueueNumber.split('-').last) ?? 0;
        final currentNum =
            int.tryParse(currentQueueNumber.split('-').last) ?? 0;

        if (userNum > currentNum) {
          remaining = userNum - currentNum;
        }
      }

      return {
        'userQueueNumber': userQueueNumber,
        'currentQueueNumber': currentQueueNumber,
        'remainingQueue': remaining,
        'userQueueId': userQueueId,
      };
    });
  }

  Future<String> takeNewQueue(String childId) async {
    final existing = await _supabase
        .from('queues')
        .select('queue_number')
        .eq('child_id', childId)
        .inFilter('status', ['Waiting', 'Called']).maybeSingle();

    if (existing != null) {
      return (existing)['queue_number'] as String;
    }
    final lastQueue = await _supabase
        .from('queues')
        .select('queue_number')
        .eq('posyandu_id', _dummyPosyanduId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    String newNumber;
    if (lastQueue != null) {
      final lastNumStr = (lastQueue)['queue_number'].toString().split('-').last;
      final lastNum = int.tryParse(lastNumStr) ?? 0;
      newNumber = 'A-${lastNum + 1}';
    } else {
      newNumber = 'A-1';
    }
    await _supabase.from('queues').insert({
      'child_id': childId,
      'posyandu_id': _dummyPosyanduId,
      'queue_number': newNumber,
      'status': 'Waiting',
    });
    return newNumber;
  }
}
