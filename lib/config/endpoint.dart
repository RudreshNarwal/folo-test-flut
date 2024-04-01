class Endpoint {
  Endpoint._();

  static const website = 'https://folomoney.com';

  static const baseUrl = 'http://localhost:8080';

  //Auth
  static const sendOtp = '/api/v1/auth/send_otp/';
  static const verifyOtp = '/api/v1/auth/verify_otp/';

  //User
  static const me = '/api/v1/users/me/';
  static const register = '/api/v1/users/register/';

  //TU
  static const getCreditScore = '/api/v1/tu/check_credit_risk/';
}
