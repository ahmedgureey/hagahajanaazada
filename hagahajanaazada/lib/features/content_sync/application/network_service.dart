import '../data/remote_data_source.dart';

/// Decides whether the content backend can be used right now.
///
/// It does not trust "the device has a network connection": captive
/// portals and blocked networks look connected. It asks the backend itself
/// with a short request and a timeout.
class NetworkService {
  NetworkService(this.remote);

  final RemoteDataSource remote;

  Future<bool> backendReachable() => remote.ping();
}
