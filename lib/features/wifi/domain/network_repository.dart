import 'wifi_network.dart';

enum NetworkIssue { invalidNetwork, invalidRecord, storage }

sealed class NetworkResult<T> {
  const NetworkResult();
}

final class NetworkSuccess<T> extends NetworkResult<T> {
  const NetworkSuccess(this.value);
  final T value;
}

final class NetworkFailure<T> extends NetworkResult<T> {
  const NetworkFailure(this.issue);
  final NetworkIssue issue;
}

class NetworkStoreException implements Exception {
  const NetworkStoreException(this.issue);
  final NetworkIssue issue;
}

abstract interface class NetworkRepository {
  Future<NetworkResult<WifiNetwork?>> load();
  Future<NetworkResult<void>> save(WifiNetwork network);
  Future<NetworkResult<void>> forget();
}
