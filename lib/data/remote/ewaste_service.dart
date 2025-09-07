import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:e_waste_app/data/models/app_user.dart';
import 'package:e_waste_app/data/models/ewaste_request.dart';
import 'package:e_waste_app/data/models/collection_center.dart';
import 'package:e_waste_app/exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EWasteService {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  EWasteService({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions =
            functions ?? FirebaseFunctions.instanceFor(region: 'us-central1'),
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _requestsCollection =>
      _firestore.collection('requests');

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _collectionCentersCollection =>
      _firestore.collection('collection_centers');

  /// Creates a new e-waste collection request.
  Future<void> createRequest(String item, String location, String uid) async {
    try {
      await _requestsCollection.add({
        'item': item,
        'location': location,
        'userId': uid,
        'status': 'pending', // Default status
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw EWasteException('Failed to create request. Please try again.');
    }
  }

  /// Retrieves a stream of requests for a specific user, ordered by creation date.
  Stream<List<EWasteRequest>> myRequests(String uid) {
    return _requestsCollection
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EWasteRequest.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      // Log the error for debugging if needed
      throw EWasteException('Failed to load your requests.');
    });
  }

  /// Retrieves all requests for a user with the 'recycler' role.
  /// Throws [UnauthorizedException] if the user is not a recycler.
  Stream<List<EWasteRequest>> allRequestsForRecycler() async* {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw UnauthorizedException();
    }

    try {
      final userDoc = await _usersCollection.doc(currentUser.uid).get();
      if (!userDoc.exists) {
        throw UnauthorizedException();
      }
      final user = EWasteUser.fromMap(userDoc.data()!);

      if (user.role != 'recycler') {
        throw UnauthorizedException();
      }

      // If authorized, yield the stream of all requests.
      yield* _requestsCollection
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => EWasteRequest.fromFirestore(doc))
            .toList();
      }).handleError((error) {
        throw EWasteException('Failed to load requests.');
      });
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw EWasteException('An error occurred while fetching requests.');
    }
  }

  /// Calls a cloud function to mark a request as complete.
  ///
  /// Requires a callable cloud function named 'completeRequest' to be deployed.
  Future<void> completeRequest(String id) async {
    try {
      final callable = _functions.httpsCallable('completeRequest');
      final result = await callable.call({'id': id});
      if (result.data['status'] != 'success') {
        throw EWasteException(
            result.data['message'] ?? 'Could not complete request.');
      }
    } on FirebaseFunctionsException catch (e) {
      throw EWasteException(e.message ?? 'Failed to complete the request.');
    } catch (e) {
      throw EWasteException('An unknown error occurred.');
    }
  }

  /// Retrieves a stream of all collection centers.
  Stream<List<CollectionCenter>> getCollectionCenters() {
    return _collectionCentersCollection.snapshots().map((snapshot) {
      try {
        return snapshot.docs
            .map((doc) => CollectionCenter.fromFirestore(doc))
            .toList();
      } catch (e) {
        // Rethrow with a more specific exception if mapping fails.
        throw EWasteException('Failed to parse collection center data.');
      }
    }).handleError((error) => throw EWasteException('Failed to load collection centers.'));
  }
}