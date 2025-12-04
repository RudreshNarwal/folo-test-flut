class Endpoint {
  Endpoint._();

  static const website = 'https://folomoney.com';

  static const baseUrl = 'https://dev-api.folo.money';
  // static const baseUrl = 'http://127.0.0.1:8000/';

  //Auth
  static const sendOtp = '/api/v1/auth/send_otp/';
  static const verifyOtp = '/api/v1/auth/verify_otp/';

  //User
  static const me = '/api/v1/users/me/';
  static const registerUser = '/api/v1/users/register/';
  static const updateUser = '/api/v1/users/:id/';
  static const userDocumentUpload = '/api/v1/user/upload-document/';
  static const finaliseRegistrationWithDtb = '/api/v1/wallet/finalize-registration/';
  static const analyzeNationalId = '/api/v1/user/analyze-id/';
  //TU
  static const getCreditScore = '/api/v1/tu/check_credit_risk/';
  static const registerForTu = '/api/v1/tu/register/';

  //Payment
  static const getPaymentHistory = '/api/v1/transactions/';
  static const getPaymentStatus = '/api/v1/transactions/:id/';
  static const getPaymentPlans = '/api/v1/payment-plans/';
  static const initiateTransaction = '/api/v1/initiate-transaction/';

  //Wallet
  static const createWallet = '/api/v1/wallet/create-wallet/';
  static const myWallet = '/api/v1/wallet/';
  static const topUp = '/api/v1/wallet/top-up/';
  static const topUpStatus = '/api/v1/wallet/:walletId/topups/:paymentId/status/';
  static const topUpHistory = '/api/v1/wallet/top-up/transactions/?page=1&page_size=100';
  static const walletDetails = '/api/v1/wallet/details/';
  static const withdrawalFee = '/api/v1/wallet/transfers/withdrawal-fee/';
  static const bankFee = '/api/v1/wallet/transfers/bank-fee/';
  static const updateMpin = '/api/v1/wallet/mpin/update/';
  static const transferHistory = '/api/v1/wallet/transfers/history/';
  static const walletToBankTransfer = '/api/v1/wallet/transfers/wallet-to-bank/';
  static const walletToWalletTransfer = '/api/v1/wallet/transfers/wallet-to-wallet/';
  static const walletToMpesaTransfer = '/api/v1/wallet/transfers/wallet-to-mpesa/';
  static const transactionStatus = '/api/v1/wallet/transactions/:transaction_id/status/';
  static const walletHistory = '/api/v1/wallet/history/';
  static const scaUpgradeJwt = '/api/v1/wallet/sca/upgrade-jwt/';
  
  //Beneficiary
  static const beneficiaries = '/api/v1/wallet/beneficiaries/';
  static const beneficiaryDetail = '/api/v1/wallet/beneficiaries/:id/';
  
  //Contact
  static const recentContacts = '/api/v1/wallet/contacts/recent/';

  // Add this endpoint to the existing class
  static const String checkContactWallet = '/api/v1/wallet/contacts/check/';

  // Add this to the existing Endpoint class
  static const String contactsBase = '/api/v1/wallet/contacts';

  // Master Data
  static const countries = '/api/v1/master/countries/';
  static const states = '/api/v1/master/states/';
  static const occupations = '/api/v1/master/occupations/';

  // Bridge International Wallet
  static const requestTosLink = '/api/v1/international-wallet/request-tos-link/';
  static const internationalCustomer = '/international-customer/';
}
