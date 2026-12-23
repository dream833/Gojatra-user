/// Ride Status Enum for Activity History
enum ActivityRideStatus {
  active,
  completed,
  cancelled,
}

/// Comprehensive Activity Ride Model
class ActivityRideModel {
  final int? numericRideId;
  final String id;
  final String rawStatus;
  final String serviceName;
  final String serviceId;
  final String date;
  final String time;
  final String fare;
  final String pickup;
  final String drop;
  final String distance;
  final String duration;
  final String paidVia;
  final String driverName;
  final String driverVehicleNumber;
  final double driverRating;
  final double? userRating;
  final String? userReview;
  final String? userReviewTags;
  final String baseFare;
  final String distanceFare;
  final String taxes;
  final ActivityRideStatus status;

  const ActivityRideModel({
    this.numericRideId,
    required this.id,
    this.rawStatus = 'completed',
    required this.serviceName,
    required this.serviceId,
    required this.date,
    required this.time,
    required this.fare,
    required this.pickup,
    required this.drop,
    required this.distance,
    required this.duration,
    required this.paidVia,
    required this.driverName,
    required this.driverVehicleNumber,
    required this.driverRating,
    this.userRating,
    this.userReview,
    this.userReviewTags,
    required this.baseFare,
    required this.distanceFare,
    required this.taxes,
    this.status = ActivityRideStatus.completed,
  });

  ActivityRideModel copyWith({
    double? driverRating,
    double? userRating,
    String? userReview,
    String? userReviewTags,
  }) {
    return ActivityRideModel(
      numericRideId: numericRideId,
      id: id,
      rawStatus: rawStatus,
      serviceName: serviceName,
      serviceId: serviceId,
      date: date,
      time: time,
      fare: fare,
      pickup: pickup,
      drop: drop,
      distance: distance,
      duration: duration,
      paidVia: paidVia,
      driverName: driverName,
      driverVehicleNumber: driverVehicleNumber,
      driverRating: driverRating ?? this.driverRating,
      userRating: userRating ?? this.userRating,
      userReview: userReview ?? this.userReview,
      userReviewTags: userReviewTags ?? this.userReviewTags,
      baseFare: baseFare,
      distanceFare: distanceFare,
      taxes: taxes,
      status: status,
    );
  }
}
