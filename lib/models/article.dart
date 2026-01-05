import 'package:digimag/utils/text_utils.dart';

/// A single news story from The Guardian Open Platform.
class Article {
  final String id;
  final String title;
  final String description;
  final String url;
  final String? image;
  final String publishedDate;
  final String section;

  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    this.image,
    required this.publishedDate,
    this.section = '',
  });

  /// Builds an article from one item of the API's `results` list.
  ///
  /// Every field is read defensively: the API leaves out `fields` for some
  /// content types, and live blogs often have no thumbnail.
  factory Article.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] is Map
        ? Map<String, dynamic>.from(json['fields'] as Map)
        : const <String, dynamic>{};
    final headline = TextUtils.stripHtml(
        (fields['headline'] ?? json['webTitle'])?.toString());
    final thumbnail = fields['thumbnail']?.toString();
    return Article(
      id: json['id']?.toString() ?? '',
      title: headline.isEmpty ? 'Untitled story' : headline,
      description: TextUtils.stripHtml(fields['trailText']?.toString()),
      url: json['webUrl']?.toString() ?? '',
      image: (thumbnail == null || thumbnail.isEmpty) ? null : thumbnail,
      publishedDate: json['webPublicationDate']?.toString() ?? '',
      section: json['sectionName']?.toString() ?? '',
    );
  }

  /// Builds an article from a bookmark saved in Firestore.
  factory Article.fromMap(Map<String, dynamic> map) {
    final image = map['image']?.toString();
    return Article(
      id: map['articleId']?.toString() ?? map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Untitled story',
      description: map['description']?.toString() ?? '',
      url: map['url']?.toString() ?? '',
      image: (image == null || image.isEmpty) ? null : image,
      publishedDate: map['publishedDate']?.toString() ?? '',
      section: map['section']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'articleId': id,
        'title': title,
        'description': description,
        'url': url,
        'image': image,
        'publishedDate': publishedDate,
        'section': section,
      };

  /// Publication time, or null when the API sent no valid date.
  DateTime? get published => DateTime.tryParse(publishedDate)?.toLocal();

  bool get hasImage => image != null && image!.isNotEmpty;

  /// Firestore document ids cannot contain `/`, which every article id has.
  String get bookmarkKey {
    final source = id.isNotEmpty ? id : url;
    return source.replaceAll('/', '__');
  }

  @override
  bool operator ==(Object other) =>
      other is Article && other.id == id && other.url == url;

  @override
  int get hashCode => Object.hash(id, url);
}
