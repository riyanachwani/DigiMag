/// A Guardian section that readers can follow, such as `world` / "World news".
class NewsSection {
  final String id;
  final String title;

  const NewsSection({required this.id, required this.title});

  factory NewsSection.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final title = json['webTitle']?.toString() ?? '';
    return NewsSection(id: id, title: title.isEmpty ? id : title);
  }

  @override
  bool operator ==(Object other) => other is NewsSection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
