import 'dart:ui';

class CreditInfo {
  String range;
  String slang;
  int score;
  Color color;

  CreditInfo(this.range, this.slang, this.score, this.color);
}

CreditInfo getCreditDetails(String grade) {
  var gradeToCreditMap = {
    'AA': CreditInfo('698-999', 'Excellent', 901, Color(0xFF1F8E3C)), // Green
    'BB': CreditInfo('690-697', 'Very Good', 694, Color(0xFF278DCD)), // Blue
    'CC': CreditInfo('675-689', 'Good', 683, Color(0xFF27A2CD)), // Light Blue
    'DD': CreditInfo('661-674', 'Above Average', 667, Color(0xFF2778CD)), // Blue
    'EE': CreditInfo('645-660', 'Average', 653, Color(0xFFF7E731)), // Yellow
    'FF': CreditInfo('623-644', 'Below Average', 633, Color(0xFFF7902B)), // Orange
    'GG': CreditInfo('594-622', 'Fair', 611, Color(0xFFF75F2B)), // Red-Orange
    'HH': CreditInfo('551-593', 'Poor', 576, Color(0xFFE0492F)), // Red
    'II': CreditInfo('490-550', 'Very Poor', 530, Color(0xFFD6312D)), // Dark Red
    'JJ': CreditInfo('1-489', 'Extremely Poor', 200, Color(0xFF7D1416)), // Maroon
    'YY': CreditInfo('NA', 'No accounts / Not enough information', -1, Color(0xFFB2B2B2)), // Gray
    'Z1': CreditInfo('NA', 'Under 18 years of age', 0, Color(0xFFB2B2B2)), // Gray
    'Z2': CreditInfo('NA', 'Individual is deceased', 0, Color(0xFFB2B2B2)), // Gray
  };

  return gradeToCreditMap[grade] ?? (throw ArgumentError('Invalid grade'));
}
