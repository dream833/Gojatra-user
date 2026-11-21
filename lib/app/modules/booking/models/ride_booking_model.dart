import '../../home/models/ride_service_model.dart';

enum RideBookingStatus {
  idle,
  searchingDriver,
  driverAssigned,
  arrived,
  inTransit,
  completed,
  cancelled,
}

class RideBookingModel {
  final String bookingId;
  final String pickupAddress;
  final String dropoffAddress;
  final RideServiceModel selectedService;
  final double estimatedFare;
  final String paymentMethod;
  final RideBookingStatus status;
  final String? captainName;
  final String? captainVehicleNumber;
  final double? captainRating;
  final String? otp;

  const RideBookingModel({
    required this.bookingId,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.selectedService,
    required this.estimatedFare,
    this.paymentMethod = 'GoPay Wallet / UPI',
    this.status = RideBookingStatus.searchingDriver,
    this.captainName = 'Rajesh Kumar',
    this.captainVehicleNumber = 'KA 05 MN 4821',
    this.captainRating = 4.89,
    this.otp = '4829',
  });
}
