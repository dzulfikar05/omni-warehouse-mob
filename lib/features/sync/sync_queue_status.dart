bool isConnectionSyncFailure(String? error) {
  if (error == null) return false;
  return RegExp(
    r'tidak dapat terhubung|tidak ada koneksi|socketexception|network is unreachable|no route to host|connection refused|connection timed out|connection timeout|failed host lookup',
    caseSensitive: false,
  ).hasMatch(error);
}

bool isPermanentSyncFailure(String status, String? error) =>
    status == 'error' && !isConnectionSyncFailure(error);

String syncQueueStatusLabel(String status, String? error) =>
    isPermanentSyncFailure(status, error)
    ? 'Gagal: ${error ?? 'perlu diperiksa'}'
    : 'Menunggu sync';
