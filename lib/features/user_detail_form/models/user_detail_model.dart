class UserDetailModel {
  final String username;
  final String age;
  final String potentialPollutationSource;
  final String category;
  final String placeName;

  UserDetailModel({
    required this.username,
    required this.age,
    required this.potentialPollutationSource,
    required this.category,
    required this.placeName,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'age': age,
      'potentialPollutationSource': potentialPollutationSource,
      'category': category,
      'placeName': placeName,
    };
  }

  factory UserDetailModel.fromJson(Map<String, dynamic> json) {
    return UserDetailModel(
      username: json['username'] ?? '',
      age: json['age'] ?? '',
      potentialPollutationSource: json['potentialPollutationSource'] ?? '',
      category: json['category'] ?? '',
      placeName: json['placeName'] ?? '',
    );
  }
}