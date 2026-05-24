/// Represents a single parking space in the grid
class ParkingSpot {
  final String id;
  bool isOccupied;

  ParkingSpot({required this.id, this.isOccupied = false});
}
