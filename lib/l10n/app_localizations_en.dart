// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BookEat';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to continue your culinary journey';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Sign In';

  @override
  String get register => 'Sign Up';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get registerSubtitle => 'Join BookEat and start reserving';

  @override
  String get fullName => 'Full Name';

  @override
  String get phone => 'Phone Number';

  @override
  String get selectRole => 'I am a';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleMerchant => 'Restaurant Owner';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get profile => 'Profile';

  @override
  String get heroSubtitle => 'Book • Pre-Order • Enjoy';

  @override
  String get discoverRestaurants => 'Discover Restaurants';

  @override
  String get searchRestaurants => 'Search restaurants...';

  @override
  String get featured => 'Featured';

  @override
  String get nearYou => 'Near You';

  @override
  String get allRestaurants => 'All Restaurants';

  @override
  String get categories => 'Categories';

  @override
  String get viewAll => 'View All';

  @override
  String get restaurantDetail => 'Restaurant Details';

  @override
  String get menu => 'Menu';

  @override
  String get reviews => 'Reviews';

  @override
  String get openingHours => 'Opening Hours';

  @override
  String get bookNow => 'Book Now';

  @override
  String get closed => 'Closed';

  @override
  String get open => 'Open';

  @override
  String get selectDateTime => 'Select Date & Time';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectTime => 'Select Time Slot';

  @override
  String get numberOfGuests => 'Number of Guests';

  @override
  String get guests => 'guests';

  @override
  String get next => 'Next';

  @override
  String get noSlotsAvailable => 'No time slots available for this date';

  @override
  String get selectTable => 'Select Your Table';

  @override
  String tableInfo(String label) {
    return 'Table $label';
  }

  @override
  String capacity(int count) {
    return 'Capacity: $count people';
  }

  @override
  String get zone => 'Zone';

  @override
  String get indoor => 'Indoor';

  @override
  String get outdoor => 'Outdoor';

  @override
  String get vip => 'VIP';

  @override
  String get available => 'Available';

  @override
  String get booked => 'Booked';

  @override
  String get selected => 'Selected';

  @override
  String get preOrder => 'Pre-Order Menu';

  @override
  String get preOrderSubtitle =>
      'Order food in advance — ready when you arrive!';

  @override
  String get skipPreOrder => 'Skip Pre-Order';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get cart => 'Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get itemAdded => 'Item added to cart';

  @override
  String get quantity => 'Qty';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get total => 'Total';

  @override
  String get bookingSummary => 'Booking Summary';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get table => 'Table';

  @override
  String get guestCount => 'Guests';

  @override
  String get preOrderItems => 'Pre-Order Items';

  @override
  String get notes => 'Special Requests';

  @override
  String get notesHint => 'Any allergies or special requests?';

  @override
  String get reservationFee => 'Reservation Fee';

  @override
  String get totalPayment => 'Total Payment';

  @override
  String get confirmBooking => 'Confirm & Pay';

  @override
  String get payment => 'Payment';

  @override
  String get paymentProcessing => 'Processing your payment...';

  @override
  String get paymentSuccess => 'Payment Successful!';

  @override
  String get paymentFailed => 'Payment Failed';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get bookingConfirmed => 'Booking Confirmed!';

  @override
  String get bookingConfirmedMsg =>
      'Your reservation has been confirmed. See you there!';

  @override
  String get myReservations => 'My Reservations';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get pending => 'Pending';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get seated => 'Seated';

  @override
  String get completed => 'Completed';

  @override
  String get noShow => 'No Show';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get cancelConfirm => 'Are you sure you want to cancel this booking?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancel';

  @override
  String get writeReview => 'Write a Review';

  @override
  String get rateExperience => 'Rate your experience';

  @override
  String get reviewHint => 'Tell us about your experience...';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get merchantDashboard => 'Dashboard';

  @override
  String get todayBookings => 'Today\'s Bookings';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get pendingReservations => 'Pending';

  @override
  String get activeReservations => 'Active';

  @override
  String get manageReservations => 'Manage Reservations';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get markSeated => 'Mark Seated';

  @override
  String get markCompleted => 'Mark Completed';

  @override
  String get markNoShow => 'Mark No-Show';

  @override
  String get manageMenu => 'Manage Menu';

  @override
  String get addCategory => 'Add Category';

  @override
  String get addMenuItem => 'Add Menu Item';

  @override
  String get editItem => 'Edit Item';

  @override
  String get deleteItem => 'Delete Item';

  @override
  String get categoryName => 'Category Name';

  @override
  String get itemName => 'Item Name';

  @override
  String get itemDescription => 'Description';

  @override
  String get itemPrice => 'Price';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get deleteConfirm => 'Are you sure you want to delete this?';

  @override
  String get manageTables => 'Manage Tables';

  @override
  String get addTable => 'Add Table';

  @override
  String get tableLabel => 'Table Label';

  @override
  String get tableCapacity => 'Capacity';

  @override
  String get tableZone => 'Zone';

  @override
  String get error => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get noData => 'No data available';

  @override
  String get loading => 'Loading...';

  @override
  String get success => 'Success';

  @override
  String get saved => 'Saved successfully';

  @override
  String get deleted => 'Deleted successfully';

  @override
  String get connectionError => 'Connection error. Please check your internet.';

  @override
  String get ok => 'OK';
}
