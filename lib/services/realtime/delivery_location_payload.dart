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
  });

  final String orderId;
  final String deliveryPartnerId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double heading;
  final double speed;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'deliveryPartnerId': deliveryPartnerId,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'heading': heading,
        'speed': speed,
        'timestamp': timestamp.toUtc().toIso8601String(),
      };
}
