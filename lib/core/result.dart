// lib/core/result.dart
sealed class Result<T> {
  const Result();
  
  const factory Result.success(T value) = Success<T>;
  const factory Result.failure(String message, {int? code}) = Failure<T>;

  bool get isSuccess => this is Success<T>;
  T? get data => this is Success<T> ? (this as Success<T>).value : null;
  String? get error => this is Failure<T> ? (this as Failure<T>).message : null;
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}

class Failure<T> extends Result<T> {
  final String message;
  final int? code;
  const Failure(this.message, {this.code});
}
