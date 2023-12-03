class Endpoint {
  Endpoint._();

  static const website = 'https://tejas.mayavi.ai';

  // static const baseUrl = 'http://127.0.0.1:8000';
  static const baseUrl = 'https://api-tejas.mayavi.ai';

  //Auth
  static const authGetUser = '/auth/get_user/';
  static const authSignUp = '/auth/signup/';
  static const authLogIn = '/auth/login/';
  static const authAuthenticate = '/auth/authenticate/';
  static const authVerify = '/auth/verify/';

  static const me = '/users/me/';

  static const sources = '/sources/';
  static const bots = '/bots/';
  static const botsAsk = '/bots/:id/ask/';
  static const sourceTypeList = '/sources/types/';

  static const transactionsCreateOrder = '/transactions/create_order/';
  static const transactionsCapture = '/transactions/capture/';

  static const subscriptionPlans = '/subscription_plans/';
}
