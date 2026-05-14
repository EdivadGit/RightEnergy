class WattTimeSignal {
  final DateTime pointTime;
  final double value;
  final String units;
  final String region;
  final String signalType;

  const WattTimeSignal({
    required this.pointTime,
    required this.value,
    required this.units,
    required this.region,
    required this.signalType,
  });

  factory WattTimeSignal.fromJson(Map<String, dynamic> json, Map<String, dynamic> meta) {
    return WattTimeSignal(
      pointTime: DateTime.parse(json['point_time'] as String),
      value: (json['value'] as num).toDouble(),
      units: (meta['units'] as String?) ?? '',
      region: (meta['region'] as String?) ?? '',
      signalType: (json['signal_type'] as String?) ?? '',
    );
  }
}
