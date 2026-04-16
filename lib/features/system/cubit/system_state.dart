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
    this.oemStatus = const OemStatus(),
  });

  final Vendor vendor;
  final OsInfo osInfo;
  final OemStatus oemStatus;

  SystemState copyWith({Vendor? vendor, OsInfo? osInfo, OemStatus? oemStatus}) {
    return SystemState(
      vendor: vendor ?? this.vendor,
      osInfo: osInfo ?? this.osInfo,
      oemStatus: oemStatus ?? this.oemStatus,
    );
  }

  @override
  List<Object> get props => [vendor, osInfo, oemStatus];
}

// I dont think we will support more oems, but who knows
class OemStatus extends Equatable {
  const OemStatus({this.asusStatus});
  final AsusStatus? asusStatus;

  @override
  List<Object?> get props => [asusStatus];
}

class AsusStatus extends Equatable {
  const AsusStatus({required this.isAsusdEnabled, required this.interfaces});
  final bool isAsusdEnabled;
  final List<AsusdInterfacesNames> interfaces;

  @override
  List<Object> get props => [isAsusdEnabled, interfaces];
}
