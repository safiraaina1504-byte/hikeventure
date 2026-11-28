class TrailRoute {
  final String name;
  final String description;
  final String duration;
  final String difficulty;

  const TrailRoute({
    required this.name,
    required this.description,
    required this.duration,
    required this.difficulty,
  });
}

class Mountain {
  final String name;
  final String location;
  final String address;
  final String height;
  final String difficulty;
  final double rating;
  final String image;
  final int weekdayFee;
  final int weekendFee;
  final int campingFee;
  final int publicTransport;
  final int privateTransport;
  final List<TrailRoute> routes;

  const Mountain({
    required this.name,
    required this.location,
    required this.address,
    required this.height,
    required this.difficulty,
    required this.rating,
    required this.image,
    required this.weekdayFee,
    required this.weekendFee,
    required this.campingFee,
    required this.publicTransport,
    required this.privateTransport,
    required this.routes,
  });
}