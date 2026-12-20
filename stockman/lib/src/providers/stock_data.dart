import 'dart:io';
import 'package:flutter/material.dart';
import '../models/farmer_profile.dart';
import '../models/cattle_profile.dart';
import '../models/weight_log.dart';
import '../models/treatment_log.dart';
import '../models/cattle_document.dart';
import 'farmer_db_service.dart';
import 'farm_db_service.dart';
import 'camp_db_service.dart';
import 'cattle_db_service.dart';
import 'weight_log_db_service.dart';
import 'treatment_log_db_service.dart';
import 'cattle_document_db_service.dart';
import 'profile_image_service.dart';

/// One adapter per signed-in navigator, including its pushed forms.
/// Outside Demo, use the existing authenticated services.
class StockScope extends InheritedWidget {
  const StockScope({
    super.key,
    required this.data,
    required this.switchUser,
    required super.child,
  });
  final StockData data;
  final VoidCallback switchUser;

  static StockScope? demo(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StockScope>();

  @override
  bool updateShouldNotify(StockScope oldWidget) => data != oldWidget.data;
}

extension StockContext on BuildContext {
  StockData get stock => StockScope.demo(this)?.data ?? const StockData();
}

/// Operations used by the phone UI. The offline adapter implements the
/// entire interface so new actions require an explicit demo implementation.
class StockData {
  const StockData();
  bool get canManageFarms => true;
  bool get canManageCamps => true;
  bool get canManageHerd => true;
  ImageProvider avatar(String url) => NetworkImage(url);
  Future<Farmer> getFarmer(String authUID) =>
      FarmerDbService().getFarmer(authUID);
  Future<void> addFarmer(Farmer farmer) => FarmerDbService().addFarmer(farmer);
  Future<Farm> createFarm(String farmerId, Farm farm) =>
      FarmDbService().createFarm(farmerId, farm);
  Future<Farm> updateFarm(Farm farm) => FarmDbService().updateFarm(farm);
  Future<List<Farm>> getFarms(String farmerId) =>
      FarmDbService().getFarms(farmerId);
  Future<void> deleteFarm(String farmId) => FarmDbService().deleteFarm(farmId);
  Future<Camp> createCamp(String farmId, Camp camp) =>
      CampDbService().createCamp(farmId, camp);
  Future<Camp> updateCamp(Camp camp) => CampDbService().updateCamp(camp);
  Future<List<Camp>> getCamps(String farmId) =>
      CampDbService().getCamps(farmId);
  Future<void> deleteCamp(String campId) => CampDbService().deleteCamp(campId);
  Future<List<Cattle>> getCattle({
    required String farmId,
    required String campId,
  }) => CattleDbService().getCattle(farmId: farmId, campId: campId);
  Future<String> addCattle({
    required String farmId,
    required String campId,
    required Cattle cattle,
  }) => CattleDbService().addCattle(
    farmId: farmId,
    campId: campId,
    cattle: cattle,
  );
  Future<void> updateCattle({
    required String cattleId,
    required Cattle cattle,
  }) => CattleDbService().updateCattle(cattleId: cattleId, cattle: cattle);
  Future<void> deleteCattle({
    required String farmId,
    required String campId,
    required String cattleId,
  }) => CattleDbService().deleteCattle(
    farmId: farmId,
    campId: campId,
    cattleId: cattleId,
  );
  Future<List<WeightLog>> getWeightLogs({required String cattleId}) =>
      WeightLogDbService().getWeightLogs(cattleId: cattleId);
  Future<String> addWeightLog({required WeightLog weightLog}) =>
      WeightLogDbService().addWeightLog(weightLog: weightLog);
  Future<List<TreatmentLog>> getTreatmentLogs({required String cattleId}) =>
      TreatmentLogDbService().getTreatmentLogs(cattleId: cattleId);
  Future<List<CattleDocument>> getDocuments({required String cattleId}) =>
      CattleDocumentDbService().getDocuments(cattleId: cattleId);
  Future<CattleDocument> uploadDocument({
    required String farmId,
    required String cattleId,
    required File file,
    required String documentType,
    String? title,
  }) => CattleDocumentDbService().uploadDocument(
    farmId: farmId,
    cattleId: cattleId,
    file: file,
    documentType: documentType,
    title: title,
  );
  Future<String> getDocumentUrl(String filePath, {int expiresIn = 3600}) =>
      CattleDocumentDbService().getDocumentUrl(filePath, expiresIn: expiresIn);
  Future<String?> uploadProfileImage(String userId, File imageFile) =>
      ProfileImageService().uploadProfileImage(userId, imageFile);
  Future<void> deleteProfileImage(String imageUrl) =>
      ProfileImageService().deleteProfileImage(imageUrl);
  Future<void> updateProfileImageUrl(String userId, String? imageUrl) =>
      ProfileImageService().updateProfileImageUrl(userId, imageUrl);
}
