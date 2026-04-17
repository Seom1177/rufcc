part of 'system_cubit.dart';

class SystemState extends Equatable {
  const SystemState({
    this.vendor = const Vendor(
      oem: OEM.other,
      serie: '',
      boardName: '',
      productFamily: '',
      biosVersion: '',
    ),
    this.osInfo = const OsInfo(sessionType: '', name: '', version: ''),
    this.backendStatus = const BackendStatus(),
  });

  final Vendor vendor;
  final OsInfo osInfo;
  final BackendStatus backendStatus;

  SystemState copyWith({
    Vendor? vendor,
    OsInfo? osInfo,
    BackendStatus? backendStatus,
  }) {
    return SystemState(
      vendor: vendor ?? this.vendor,
      osInfo: osInfo ?? this.osInfo,
      backendStatus: backendStatus ?? this.backendStatus,
    );
  }

  @override
  List<Object> get props => [vendor, osInfo, backendStatus];
}

// I dont think we will support more oems, but who knows
class BackendStatus extends Equatable {
  const BackendStatus({this.asusStatus, this.cardwireSupport = false});
  final AsusStatus? asusStatus;
  final bool cardwireSupport;

  BackendStatus copyWith({AsusStatus? asusStatus, bool? cardwireSupport}) {
    return BackendStatus(
      asusStatus: asusStatus ?? this.asusStatus,
      cardwireSupport: cardwireSupport ?? this.cardwireSupport,
    );
  }

  @override
  List<Object?> get props => [asusStatus, cardwireSupport];
}
