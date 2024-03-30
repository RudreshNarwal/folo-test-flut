class Endpoint {
  Endpoint._();

  static const website = 'https://folomoney.com';

  static const baseUrl = 'https://dev-api.folo.money';

  //Auth
  static const sendOtp = '/api/v1/auth/send_otp/';
  static const verifyOtp = '/api/v1/auth/verify_otp/';

  //User
  static const me = '/api/v1/users/me/';
  static const register = '/api/v1/users/register/';

  static const sources = '/sources/';
  static const bots = '/bots/';
  static const botsAsk = '/bots/:id/ask/';
  static const sourceTypeList = '/sources/types/';

  static const transactionsCreateOrder = '/transactions/create_order/';
  static const transactionsCapture = '/transactions/capture/';

  static const subscriptionPlans = '/subscription_plans/';
}
