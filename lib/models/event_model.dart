/// Catégorie d'un événement universitaire.
enum EventCategory {
  conference('Conférence'),
  workshop('Atelier'),
  sport('Sport'),
  campusDay('Journée universitaire');

  const EventCategory(this.label);
  final String label;
}

/// Un événement du campus.
class EventModel {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final EventCategory category;
  final String? link; // Lien d'inscription ou d'information (optionnel)
  final double? latitude; // Pour la carte (étape localisation)
  final double? longitude;
  final bool isFavorite;

  const EventModel({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.location,
    required this.category,
    this.link,
    this.latitude,
    this.longitude,
    this.isFavorite = false,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  EventModel copyWith({bool? isFavorite}) {
    return EventModel(
      id: id,
      title: title,
      description: description,
      date: date,
      location: location,
      category: category,
      link: link,
      latitude: latitude,
      longitude: longitude,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'date': date.toIso8601String(),
    'location': location,
    'category': category.name,
    'link': link,
    'latitude': latitude,
    'longitude': longitude,
    'isFavorite': isFavorite ? 1 : 0,
  };

  factory EventModel.fromMap(Map<String, dynamic> map) => EventModel(
    id: map['id'] as int?,
    title: map['title'] as String,
    description: map['description'] as String,
    date: DateTime.parse(map['date'] as String),
    location: map['location'] as String,
    category: EventCategory.values.byName(map['category'] as String),
    link: map['link'] as String?,
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
    isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
  );
}
