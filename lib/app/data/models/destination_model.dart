class DestinationModel {
  final String id;
  final String name;
  final String country;
  final String? imageUrl;
  final double? rating;

  DestinationModel({
    required this.id,
    required this.name,
    required this.country,
    this.imageUrl,
    this.rating,
  });

  factory DestinationModel.fromMap(Map<String, dynamic> map) =>
      DestinationModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        country: map['country'] ?? '',
        imageUrl: map['imageUrl'],
        rating: (map['rating'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'country': country,
    'imageUrl': imageUrl,
    'rating': rating,
  };
}
