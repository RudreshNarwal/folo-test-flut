class Endpoint {
  Endpoint._();

  static const website = 'https://folomoney.com';

  static const baseUrl = 'http://127.0.0.1:8080';

  //Auth
  static const sendOtp = '/api/v1/auth/send_otp/';
  static const verifyOtp = '/api/v1/auth/verify_otp/';

  //User
  static const me = '/api/v1/users/me/';
  static const register = '/api/v1/users/register/';

}
