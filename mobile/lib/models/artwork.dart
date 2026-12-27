/// نموذج القطعة الذي يستقبله التطبيق من Backend الخاص بالمشروع.
class Artwork {
  const Artwork({
    required this.objectId,
    this.title,
    this.artist,
    this.culture,
    this.period,
    this.date,
    this.medium,
    this.department,
    this.imageSmall,
    this.image,
    required this.isPublicDomain,
    this.objectUrl,
  });

  final int objectId;
  final String? title;
  final String? artist;
  final String? culture;
  final String? period;
  final String? date;
  final String? medium;
  final String? department;
  final String? imageSmall;
  final String? image;
  final bool isPublicDomain;
  final String? objectUrl;

  factory Artwork.fromJson(Map<String, dynamic> json) => Artwork(
        objectId: json['objectId'] as int,
        title: json['title'] as String?,
        artist: json['artist'] as String?,
        culture: json['culture'] as String?,
        period: json['period'] as String?,
        date: json['date'] as String?,
        medium: json['medium'] as String?,
        department: json['department'] as String?,
        imageSmall: json['imageSmall'] as String?,
        image: json['image'] as String?,
        isPublicDomain: json['isPublicDomain'] as bool? ?? false,
        objectUrl: json['objectUrl'] as String?,
      );
}
