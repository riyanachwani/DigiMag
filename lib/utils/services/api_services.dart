import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class ApiService {
  final String _baseUrl = 'https://content.guardianapis.com';
  final String _apiKey = 'c59a2cb1-3053-4438-8af0-c0346036ad94';

  // Fetch available sections (categories)
  Future<List<String>> getAvailableCategories() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/sections?api-key=$_apiKey'),
    );

    if (response.statusCode == 200) {
      log("✅ CATEGORIES LIST FETCHED FROM THE GUARDIAN API");
      final data = jsonDecode(response.body);
      final List sections = data['response']['results'];
      return sections.map<String>((section) => section['id']).toList();
    } else {
      throw Exception('❌ Failed to load categories');
    }
  }

  // Fetch latest news
  Future<List<Article>> getLatestNews() async {
    final response = await http.get(
      Uri.parse(
          '$_baseUrl/search?order-by=newest&show-fields=headline,thumbnail,trailText&api-key=$_apiKey'),
    );

    if (response.statusCode == 200) {
      log("✅ LATEST NEWS FETCHED FROM THE GUARDIAN API");
      final data = jsonDecode(response.body);
      final List articlesJson = data['response']['results'];
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('❌ Failed to load latest news');
    }
  }

  // Fetch articles by category
  // Fetch articles by category
  Future<List<Article>> getArticlesByCategory(String category) async {
    final url =
        '$_baseUrl/search?section=$category&show-fields=headline,thumbnail,trailText&api-key=$_apiKey';
    log("🌐 Fetching articles for category: $category");
    log("🔗 API URL: $url");

    final response = await http.get(Uri.parse(url));

    log("HTTP Status Code: ${response.statusCode}");
    log("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      log("✅ ARTICLES FOR CATEGORY '$category' FETCHED");
      final data = jsonDecode(response.body);
      final List articlesJson = data['response']['results'];

      if (articlesJson.isEmpty) {
        log("⚠️ No articles found for category: $category");
      }

      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      log("❌ Failed to load articles for category: $category");
      throw Exception('❌ Failed to load articles for category: $category');
    }
  }

  Future<Map<String, String>> getSectionIds() async {
    final url = '$_baseUrl/sections?api-key=$_apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List sections = data['response']['results'];

      // Create a map with section names and their corresponding section IDs
      Map<String, String> sectionIds = {};
      for (var section in sections) {
        sectionIds[section['id']] =
            section['webTitle']; // Mapping section ID to section name
      }
      log("✅ Sections fetched: ${sectionIds.keys}");
      return sectionIds;
    } else {
      throw Exception('❌ Failed to load sections');
    }
  }

// Modify getArticlesByCategories to accept a list of sectionIds and fetch articles for each one.
Future<List<Article>> getArticlesByCategories(List<String> sectionIds) async {
  List<Article> allArticles = [];
  
  for (var sectionId in sectionIds) {
    final url =
        '$_baseUrl/search?section=$sectionId&show-fields=headline,thumbnail,trailText&api-key=$_apiKey';

    log("🌐 Fetching articles for section ID: $sectionId");
    log("🔗 API URL: $url");

    final response = await http.get(Uri.parse(url));

    log("HTTP Status Code for section ID $sectionId: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List articlesJson = data['response']['results'];

      if (articlesJson.isNotEmpty) {
        final articles =
            articlesJson.map((json) => Article.fromJson(json)).toList();
        log("✅ Found ${articles.length} articles for section ID: $sectionId");
        allArticles.addAll(articles);  // Add the fetched articles to the list
      } else {
        log("⚠️ No articles found for section ID: $sectionId");
      }
    } else {
      log("❌ Failed to load articles for section ID: $sectionId");
    }
  }
  return allArticles;
}

  // Search articles by query
  Future<List<Article>> searchArticles(String query) async {
    final encodedQuery =
        Uri.encodeQueryComponent(query); // ✅ Encode the search query
    final response = await http.get(
      Uri.parse(
          '$_baseUrl/search?q=$encodedQuery&show-fields=headline,thumbnail,trailText&api-key=$_apiKey'),
    );

    if (response.statusCode == 200) {
      log("✅ SEARCH RESULTS FETCHED FOR QUERY: '$query'");
      final data = jsonDecode(response.body);
      final List articlesJson = data['response']['results'];
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('❌ Failed to search articles for query: $query');
    }
  }
}

class Article {
  final String id;
  final String title;
  final String description;
  final String url;
  final String? image;
  final String publishedDate;
  final String category; // This is the section name
  final String categoryforHome; // This is the ID used for home categories

  Article({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    this.image,
    required this.publishedDate,
    required this.category,
    required this.categoryforHome,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] ?? '', // Ensure there's a fallback if 'id' is null
      title: json['fields']['headline'] ?? "No Title", // Handle null titles
      description: json['fields']['trailText'] ??
          "No Description", // Handle missing descriptions
      url: json['webUrl'] ?? '', // Ensure URL is available
      image: json['fields']['thumbnail'] ?? "", // Handle null images
      publishedDate: json['webPublicationDate'] ?? "", // Handle missing date
      category: json['sectionName'] ??
          'General', // Use a default value for 'category'
      categoryforHome: json['sectionId'] ?? '', // Handle category for home
    );
  }
}
