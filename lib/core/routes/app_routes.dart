abstract final class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const explore = '/explore';
  static const tutorProfile = '/tutor-profile'; // argument : String tutorId
  static const offerDetail = '/offer-detail'; // argument : String offerId
  static const booking = '/booking'; // argument : String offerId
  static const payment = '/payment'; // argument : BookingModel (id vide)
  static const confirmation = '/confirmation'; // argument : String bookingId
  static const mySessions = '/my-sessions';
  static const sessionDetail = '/session-detail'; // argument : String bookingId
  static const review = '/review'; // argument : String bookingId
  static const createOffer = '/create-offer';
  static const myOffers = '/my-offers';
  static const wallet = '/wallet';
  static const quiz = '/quiz';
  static const settings = '/settings';
  static const profileEdit = '/profile-edit';
  static const about = '/about';
  static const aiAssistant = '/ai-assistant';
}
