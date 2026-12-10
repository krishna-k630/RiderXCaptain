class DeliveryLocationPayload {
  const DeliveryLocationPayload({
    required this.orderId,
    required this.deliveryPartnerId,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.heading,
    required this.speed,
    required this.timestamp,
    this.sequence,
  });

  final String orderId;
  final String deliveryPartnerId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double heading;
  final double speed;
  final DateTime timestamp;

  /// Per-ride publish counter. Lets customers drop duplicates and late events.
  final int? sequence;

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'deliveryPartnerId': deliveryPartnerId,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'heading': heading,
        'speed': speed,
        'timestamp': timestamp.toUtc().toIso8601String(),
        if (sequence != null) 'sequence': sequence,
      };
}
