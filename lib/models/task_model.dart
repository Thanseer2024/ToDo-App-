class Task {
  final String id;
  final String title;
  final String categoryId;
  final bool isDone;
  final String dateGroup; // 'Today', 'Tomorrow', 'Fri, Oct 04, 2019', etc.

  Task({
    required this.id,
    required this.title,
    required this.categoryId,
    this.isDone = false,
    required this.dateGroup,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'isDone': isDone,
    'dateGroup': dateGroup,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    categoryId: json['categoryId'],
    isDone: json['isDone'],
    dateGroup: json['dateGroup'],
  );
}
