import 'package:flutter_test/flutter_test.dart';
import 'package:omni_warehouse_mob/features/sync/sync_queue_status.dart';

void main() {
  test(
    'connection failures stay queued for sync instead of appearing failed',
    () {
      const networkMessage = 'Tidak dapat terhubung ke server backend.';

      expect(isConnectionSyncFailure(networkMessage), isTrue);
      expect(isPermanentSyncFailure('error', networkMessage), isFalse);
      expect(syncQueueStatusLabel('error', networkMessage), 'Menunggu sync');
    },
  );

  test('non-network failures remain visible as failures', () {
    const validationMessage = 'SKU tidak ditemukan.';

    expect(isPermanentSyncFailure('error', validationMessage), isTrue);
    expect(
      syncQueueStatusLabel('error', validationMessage),
      'Gagal: $validationMessage',
    );
  });
}
