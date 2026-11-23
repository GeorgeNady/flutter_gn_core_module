/// Normalized network connectivity status.
enum ConnectionStatus {
  wifi,
  mobile,
  ethernet,
  vpn,
  other,
  none;

  bool get isConnected => this != ConnectionStatus.none;
}
