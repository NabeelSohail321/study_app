import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adminContentPage.dart';


class adminDashboard extends StatefulWidget {
  const adminDashboard({super.key});

  @override
  State<adminDashboard> createState() => _adminDashboardState();
}

class _adminDashboardState extends State<adminDashboard> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  DateTime? _lastBackPressed;

  // Replace these with your actual admin pages
  final List<Widget> _pages = [
    AdminUsersPage(),
    AdminContentPage(),
    AdminAnalyticsPage(),
    AdminSettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadLastTabIndex();
    _pageController = PageController(initialPage: _selectedIndex);

    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  Future<void> _loadLastTabIndex() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int savedIndex = prefs.getInt('adminSelectedTab') ?? 0;
    setState(() {
      _selectedIndex = savedIndex;
      _pageController = PageController(initialPage: savedIndex);
    });
  }

  Future<void> _saveTabIndex(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('adminSelectedTab', index);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(index);
      _animationController.reset();
      _animationController.forward();
    });
    _saveTabIndex(index);
  }

  Future<bool> _onWillPop() async {
    if (_selectedIndex > 0) {
      setState(() {
        _selectedIndex--;
        _pageController.jumpToPage(_selectedIndex);
        _animationController.reset();
        _animationController.forward();
      });
      _saveTabIndex(_selectedIndex);
      return false;
    }

    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.shortestSide >= 600;

    final double iconSize = isTablet ? 32 : 24;
    final double selectedFontSize = isTablet ? 16 : screenSize.width * 0.03;
    final double unselectedFontSize = isTablet ? 14 : screenSize.width * 0.028;
    final double borderRadius = screenSize.width * 0.03;
    final double marginSize = screenSize.width * 0.04;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        extendBody: true,
        backgroundColor: isDarkMode ? Color(0xFF121212) : Color(0xFFE0F7FA),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
              _saveTabIndex(index);
            },
            children: _pages,
            physics: BouncingScrollPhysics(),
          ),
        ),
        bottomNavigationBar: Container(
          margin: EdgeInsets.all(marginSize),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: isDarkMode ? Color(0xFF263238) : Colors.white,
              selectedItemColor: isDarkMode ? Color(0xFF80DEEA) : Color(0xFF006064),
              unselectedItemColor: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              elevation: 0,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedLabelStyle: TextStyle(
                fontSize: selectedFontSize,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: unselectedFontSize,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
              items: [
                _buildNavItem(
                  icon: Icons.people_outline,
                  activeIcon: Icons.people,
                  label: 'Users',
                  isSelected: _selectedIndex == 0,
                  iconSize: iconSize,
                ),
                _buildNavItem(
                  icon: Icons.library_books_outlined,
                  activeIcon: Icons.library_books,
                  label: 'Content',
                  isSelected: _selectedIndex == 1,
                  iconSize: iconSize,
                ),
                _buildNavItem(
                  icon: Icons.analytics_outlined,
                  activeIcon: Icons.analytics,
                  label: 'Analytics',
                  isSelected: _selectedIndex == 2,
                  iconSize: iconSize,
                ),
                _buildNavItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: 'Settings',
                  isSelected: _selectedIndex == 3,
                  iconSize: iconSize,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    required double iconSize,
  }) {
    return BottomNavigationBarItem(
      icon: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isSelected ? activeIcon : icon,
          key: ValueKey<bool>(isSelected),
          size: iconSize,
        ),
      ),
      label: label,
    );
  }
}

// Placeholder pages - replace with your actual admin pages
class AdminUsersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Users Management'));
  }
}



class AdminAnalyticsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Analytics Dashboard'));
  }
}

class AdminSettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body:  Center(child: Text('Admin Settings')));
  }
}