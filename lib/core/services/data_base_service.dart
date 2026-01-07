import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/firebase_service.dart';
import 'package:hack4delhi/features/user_detail_form/models/user_detail_model.dart';
import 'package:hack4delhi/features/user_detail_form/models/pollution_status_model.dart';

class DatabaseService {
  final _firestore = FirebaseService.firestore;
  
  // USER DETAILS METHODS
  
  UserDetailModel? _userDataFromFirebase(DocumentSnapshot doc) {
    if (!doc.exists) return null;
    
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) return null;
    
    return UserDetailModel.fromJson(data);
  }
  
  Future<UserDetailModel?> addNewUserDetail({
    required String userId,
    required String username,
    required String placeName,
    required String age,
    required String category,
    String? potentialPollutationSource,
  }) async {
    try {
      final docRef = _firestore.collection("users_details").doc(userId);
      
      final userData = {
        'username': username,
        'placeName': placeName,
        'age': age,
        'category': category,
        'potentialPollutationSource': potentialPollutationSource ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      };
      
      await docRef.set(userData);
      
      final doc = await docRef.get();
      return _userDataFromFirebase(doc);
    } catch (e) {
      debugPrint("Add user detail error: $e");
      return null;
    }
  }
  
  Future<UserDetailModel?> getUserDetail(String userId) async {
    try {
      final doc = await _firestore.collection("users_details").doc(userId).get();
      return _userDataFromFirebase(doc);
    } catch (e) {
      debugPrint("Get user detail error: $e");
      return null;
    }
  }
  
  Future<bool> updateUserDetail({
    required String userId,
    Map<String, dynamic>? updates,
  }) async {
    try {
      if (updates == null || updates.isEmpty) return false;
      
      await _firestore.collection("users_details").doc(userId).update({
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      return true;
    } catch (e) {
      debugPrint("Update user detail error: $e");
      return false;
    }
  }
  
  Stream<UserDetailModel?> userDetailStream(String userId) {
    return _firestore
        .collection("users_details")
        .doc(userId)
        .snapshots()
        .map((doc) => _userDataFromFirebase(doc));
  }
  
  // POLLUTION STATUS METHODS
  
  PollutionStatusModel? _pollutionStatusFromFirebase(DocumentSnapshot doc) {
    if (!doc.exists) return null;
    
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) return null;
    
    return PollutionStatusModel.fromJson(data);
  }
  
  Future<bool> savePollutionStatus({
    required String userId,
    required String placeName,
    required double lat,
    required double lng,
    required int co,
    required int no2,
    required int so2,
    required int pm_10,
    required int pm_25,
  }) async {
    try {
      final docRef = _firestore
          .collection("users_details")
          .doc(userId)
          .collection("pollution_storage")
          .doc(placeName);
      
      await docRef.set({
        'lat': lat,
        'lng': lng,
        'CO': co,
        'NO2': no2,
        'SO2': so2,
        'pm_10': pm_10,
        'pm_25': pm_25,
        'timestamp': FieldValue.serverTimestamp(),
      });
      
      return true;
    } catch (e) {
      debugPrint("Save pollution status error: $e");
      return false;
    }
  }
  
  Future<PollutionStatusModel?> getPollutionStatus({
    required String userId,
    required String placeName,
  }) async {
    try {
      final doc = await _firestore
          .collection("users_details")
          .doc(userId)
          .collection("pollution_storage")
          .doc(placeName)
          .get();
      
      return _pollutionStatusFromFirebase(doc);
    } catch (e) {
      debugPrint("Get pollution status error: $e");
      return null;
    }
  }
  
  Stream<List<PollutionStatusModel>> pollutionStatusListStream(String userId) {
    return _firestore
        .collection("users_details")
        .doc(userId)
        .collection("pollution_storage")
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _pollutionStatusFromFirebase(doc))
            .where((pollution) => pollution != null)
            .cast<PollutionStatusModel>()
            .toList());
  }
  
  Future<List<PollutionStatusModel>> getAllPollutionStatuses(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection("users_details")
          .doc(userId)
          .collection("pollution_storage")
          .get();
      
      return querySnapshot.docs
          .map((doc) => _pollutionStatusFromFirebase(doc))
          .where((pollution) => pollution != null)
          .cast<PollutionStatusModel>()
          .toList();
    } catch (e) {
      debugPrint("Get all pollution statuses error: $e");
      return [];
    }
  }
}