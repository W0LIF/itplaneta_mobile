class ParserItem {
  final String title;
  final String link;
  final String? content;
  final String? sourcePage;
  final String? site;

  ParserItem({
    required this.title,
    required this.link,
    this.content,
    this.sourcePage,
    this.site,
  });

  factory ParserItem.fromJson(Map<String, dynamic> json) {
    return ParserItem(
      title: json['title'] ?? '',
      link: json['link'] ?? '',
      content: json['content'],
      sourcePage: json['source_page']?.toString(),
      site: json['site'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'link': link,
      'content': content,
      'source_page': sourcePage,
      'site': site,
    };
  }
}

class Category {
  final String id;
  final String name;
  final String file;

  Category({required this.id, required this.name, required this.file});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      file: json['file'],
    );
  }
}