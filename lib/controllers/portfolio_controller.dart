import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../data/portfolio_data.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/skill_model.dart';

class PortfolioController extends GetxController {
  String get name => PortfolioData.name;
  String get role => PortfolioData.role;
  String get location => PortfolioData.location;
  String get email => PortfolioData.email;
  String get github => PortfolioData.github;
  String get linkedin => PortfolioData.linkedin;
  String get aboutMe => PortfolioData.aboutMe;

  List<ExperienceModel> get experiences => PortfolioData.experiences;
  List<ProjectModel> get projects => PortfolioData.projects;
  List<SkillModel> get skills => PortfolioData.skills;
  
  String get degree => PortfolioData.degree;
  String get institution => PortfolioData.institution;
  String get graduationYear => PortfolioData.graduationYear;

  // ---------------------------------------------------------------
  // CV (opened from the Projects section popup)
  // ---------------------------------------------------------------
  String get cvAssetPath => PortfolioData.cvAssetPath;
  String get cvFileName => PortfolioData.cvFileName;

  /// True once the asset check below has finished.
  final RxBool cvChecked = false.obs;

  /// True when the CV PDF is actually bundled with the app. Until you add
  /// the file the popup shows a friendly "coming soon" state instead of a
  /// broken PDF frame.
  final RxBool cvAvailable = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkCvAvailability();
  }

  Future<void> _checkCvAvailability() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      cvAvailable.value = manifest.listAssets().contains(cvAssetPath);
    } catch (_) {
      cvAvailable.value = false;
    } finally {
      cvChecked.value = true;
    }
  }
}
