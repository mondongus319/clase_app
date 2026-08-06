class DocumentModel {
  final String title;
  final String subject;
  final String topic;
  final String grade;
  final String duration;
  final List<String> resources;
  final String additionalInfo;

  final String objective;
  final String activity;
  final String evaluation;

  DocumentModel({
    this.title = '',
    this.subject = '',
    this.topic = '',
    this.grade = '',
    this.duration = '',
    this.resources = const [],
    this.additionalInfo = '',
    this.objective = '',
    this.activity = '',
    this.evaluation = '',
  });
}