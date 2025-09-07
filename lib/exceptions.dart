/// Base class for all authentication-related exceptions.
class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}

/// Thrown if the password is not strong enough.
class WeakPasswordException extends AuthException {
  WeakPasswordException() : super('The password provided is too weak.');
}

/// Thrown if there is an account with the given email.
class EmailAlreadyInUseException extends AuthException {
  EmailAlreadyInUseException()
    : super('An account already exists for that email.');
}

/// Thrown if there is no user corresponding to the given credentials.
class UserNotFoundException extends AuthException {
  UserNotFoundException() : super('No user found for that email.');
}

/// Thrown if the password is wrong.
class WrongPasswordException extends AuthException {
  WrongPasswordException() : super('Wrong password provided for that user.');
}

/// Base class for all e-waste service related exceptions.
class EWasteException implements Exception {
  final String message;

  EWasteException(this.message);

  @override
  String toString() => message;
}

/// Thrown if a user is not authorized to perform an action.
class UnauthorizedException extends EWasteException {
  UnauthorizedException() : super('You are not authorized to perform this action.');
}
