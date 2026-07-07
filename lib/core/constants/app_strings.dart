// lib/core/constants/app_strings.dart

class AppStrings {
  // ── WELCOME & HEADER ──
  static const welcomeBack = 'Welcome back,';
  static const ordersTab = 'Orders';

  // ── SEARCH ──
  static const searchPlaceholder = 'Search cakes, flavors...';
  static const foundCakes = 'Found cakes';
  static const noCakesFound = 'No cakes match';

  // ── HERO BANNER ──
  static const deliciousCakes = 'Delicious Cakes';
  static const bakedWithLove = 'Baked with love';
  static const orderNow = 'Order Now';

  // ── MILESTONES ──
  static const specialMilestones = 'Special Milestones & Dates 📅';
  static const milestonesDescription = "Save your partner's birthday or anniversary and get 10% off!";

  // ── SECTIONS ──
  static const categories = 'Categories';
  static const popularCakes = 'Popular Cakes';
  static const seeAll = 'See All';
  static const noCategoriesAvailable = 'No categories available';

  // ── BOTTOM NAV ──
  static const navHome = 'Home';
  static const navCategories = 'Categories';
  static const navCart = 'Cart';
  static const navOrders = 'Orders';
  static const navProfile = 'Profile';

  // ── ERROR MESSAGES ──
  static const errorFailedToRefresh = 'Failed to refresh:';
  static const errorFailedToLoadCategories = 'Failed to load categories';
  static const errorFailedToLoadOrders = 'Failed to load orders';
  static const errorNoAuthenticatedUser = 'No authenticated user found';
  static const errorListeningToOrders = 'Error listening to orders:';

  // ── SUCCESS MESSAGES ──
  static const successCategoriesInitialized = '✅ Categories initialized in Firestore!';

  // ── CURRENCY ──
  static const currencyTsh = 'Tsh';

  // ── PRICE FORMATTING ──
  static String formatPrice(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '$currencyTsh $formatted';
  }
}