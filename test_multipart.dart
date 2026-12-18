import 'package:dio/dio.dart';

void main() {
  final parameter1 = {
    'proof[]': [
      MultipartFile.fromString('test1', filename: 'test1.jpg'),
      MultipartFile.fromString('test2', filename: 'test2.jpg'),
    ]
  };
  final parameter2 = {
    'proof': [
      MultipartFile.fromString('test1', filename: 'test1.jpg'),
      MultipartFile.fromString('test2', filename: 'test2.jpg'),
    ]
  };

  final formData1 = FormData.fromMap(parameter1, ListFormat.multiCompatible);
  print('--- with proof[] and multiCompatible ---');
  for (var entry in formData1.fields) {
    print('${entry.key}: ${entry.value}');
  }
  for (var entry in formData1.files) {
    print('${entry.key}: MultipartFile(${entry.value.filename})');
  }

  final formData2 = FormData.fromMap(parameter2, ListFormat.multiCompatible);
  print('--- with proof and multiCompatible ---');
  for (var entry in formData2.fields) {
    print('${entry.key}: ${entry.value}');
  }
  for (var entry in formData2.files) {
    print('${entry.key}: MultipartFile(${entry.value.filename})');
  }
}
