import 'package:hirely/core/core.dart';

class Company extends Entity {
  const Company({
    required this.id,
    required this.name,
    required this.industry,
    required this.city,
    required this.employees,
    required this.founded,
    required this.about,
  });

  @override
  final String id;
  final String name;
  final String industry;
  final String city;
  final String employees;
  final int founded;
  final String about;

  @override
  List<Object?> get props => [
    id,
    name,
    industry,
    city,
    employees,
    founded,
    about,
  ];
}

class Review extends Entity {
  const Review({
    required this.id,
    required this.companyId,
    required this.role,
    required this.rating,
    required this.pros,
    required this.cons,
    required this.at,
    this.isMine = false,
  });

  @override
  final String id;
  final String companyId;
  final String role;
  final int rating;
  final String pros;
  final String cons;
  final DateTime at;
  final bool isMine;

  @override
  List<Object?> get props => [
    id,
    companyId,
    role,
    rating,
    pros,
    cons,
    at,
    isMine,
  ];
}

/// A followed company; its id is the company id.
class Follow extends Entity {
  const Follow({required this.id});

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Average rating rounded to one decimal, or null without reviews.
double? averageRating(Iterable<Review> reviews) => reviews.isEmpty
    ? null
    : (reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length * 10)
              .round() /
          10;
