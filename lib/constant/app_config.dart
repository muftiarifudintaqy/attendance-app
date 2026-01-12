class AppConfig {
  static const Map<String, int> timeInStart = {
    'hour': 7,
    'minute': 0
  };

  static const Map<String, int> presenceStart = {
    'hour': 6,
    'minute': 0
  };
  
  static const List<String> groups = [
    'Finance',
    'Information Technology',
    'Product Development',
    'Sales',
    'Customer Support',
  ];

  static const Map<String, double> validLoc = {
    'lat': 24.4645888,
    'lng': 39.6066816
  };

  static const double presenceRadius = 50;

  // Cloudinary configuration
  static const String cloudinaryCloudName = '';
  static const String cloudinaryUploadPreset = '';
}