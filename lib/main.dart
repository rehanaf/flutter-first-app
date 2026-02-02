import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp()); // Tambahkan const di sini
}

// State Management Sederhana untuk Tema
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system);
  
  void setThemeMode(ThemeMode mode) {
    value = mode;
  }
}

final themeNotifier = ThemeNotifier();

class MyApp extends StatelessWidget {
  // PERBAIKAN 1: Tambahkan const pada constructor
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Reyyxile App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.googleSansFlexTextTheme(),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            textTheme: GoogleFonts.googleSansFlexTextTheme(),
            useMaterial3: true,
          ),
          themeMode: themeMode,
          home: const ResponsiveHomePage(),
        );
      },
    );
  }
}

// Kelas Helper untuk Responsivitas
class ResponsiveLayout {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1024;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1024;

  static double getResponsivePadding(BuildContext context) {
    if (isDesktop(context)) return 32;
    if (isTablet(context)) return 24;
    return 16;
  }

  static int getGridCrossAxisCount(BuildContext context) {
    if (isDesktop(context)) return 3;
    if (isTablet(context)) return 2;
    return 1;
  }
}

class ResponsiveHomePage extends StatefulWidget {
  const ResponsiveHomePage({super.key});

  @override
  State<ResponsiveHomePage> createState() => _ResponsiveHomePageState();
}

class _ResponsiveHomePageState extends State<ResponsiveHomePage> {
  int _selectedIndex = 0;
  
  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Home',
      screen: const HomeScreen(),
    ),
    NavigationItem(
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
      label: 'Search',
      screen: const SearchScreen(),
    ),
    NavigationItem(
      icon: Icons.favorite_outline,
      selectedIcon: Icons.favorite,
      label: 'Favorites',
      screen: const FavoritesScreen(),
    ),
    NavigationItem(
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: 'Profile',
      screen: const ProfileScreen(),
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTablet = ResponsiveLayout.isTablet(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    // Desktop Layout - Permanent Navigation Rail
    if (isDesktop) {
      return Scaffold(
        drawer: _buildDrawer(context),
        endDrawer: _buildProfileDrawer(context),
        body: Row(
          children: [
            // Navigation Rail
            NavigationRail(
              backgroundColor: colorScheme.surface,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
              labelType: NavigationRailLabelType.selected,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.flutter_dash,
                        color: colorScheme.onPrimary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'MyApp',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: _navigationItems
                  .map((item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: Text(item.label),
                      ))
                  .toList(),
            ),
            // Main Content
            Expanded(
              child: Column(
                children: [
                  _buildDesktopAppBar(context),
                  Expanded(child: _navigationItems[_selectedIndex].screen),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Tablet Layout - Drawer + Bottom Nav
    if (isTablet) {
      return Scaffold(
        appBar: _buildAppBar(context),
        drawer: _buildDrawer(context),
        endDrawer: _buildProfileDrawer(context),
        body: Row(
          children: [
            // Side Navigation (optional for tablet landscape)
            if (MediaQuery.of(context).orientation == Orientation.landscape)
              NavigationRail(
                backgroundColor: colorScheme.surface,
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onItemTapped,
                labelType: NavigationRailLabelType.all,
                destinations: _navigationItems
                    .map((item) => NavigationRailDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: Text(item.label),
                        ))
                    .toList(),
              ),
            Expanded(child: _navigationItems[_selectedIndex].screen),
          ],
        ),
        bottomNavigationBar:
            MediaQuery.of(context).orientation == Orientation.portrait
                ? _buildBottomNavigationBar(context)
                : null,
      );
    }

    // Mobile Layout - Standard
    return Scaffold(
      appBar: _buildAppBar(context),
      drawer: _buildDrawer(context),
      endDrawer: _buildProfileDrawer(context),
      body: _navigationItems[_selectedIndex].screen,
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMobile = ResponsiveLayout.isMobile(context);

    return AppBar(
      backgroundColor: colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: Icon(
            Icons.menu,
            color: colorScheme.onSurface,
          ),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.flutter_dash,
              color: colorScheme.onPrimary,
              size: isMobile ? 20 : 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'MyApp',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: isMobile ? 18 : 20,
            ),
          ),
        ],
      ),
      actions: [
        if (!isMobile)
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: colorScheme.onSurface),
            onPressed: () {},
          ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () => Scaffold.of(context).openEndDrawer(),
                child: CircleAvatar(
                  radius: isMobile ? 16 : 18,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Text(
                    'JD',
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                ),
              );
            }
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: colorScheme.onSurface),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'Menu',
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _navigationItems[_selectedIndex].label,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.search, color: colorScheme.onSurface),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: colorScheme.onSurface),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () => Scaffold.of(context).openEndDrawer(),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        'JD',
                        style: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'John Doe',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, color: colorScheme.onSurface),
                  ],
                ),
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return NavigationBar(
      backgroundColor: colorScheme.surface,
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onItemTapped,
      destinations: _navigationItems
          .map((item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ))
          .toList(),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Drawer(
      backgroundColor: colorScheme.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colorScheme.primary,
                  child: Text(
                    'JD',
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'John Doe',
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'john.doe@example.com',
                  // PERBAIKAN 2: Ganti withOpacity dengan withValues (Flutter 3.27+)
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard, color: colorScheme.onSurface),
            title: Text('Dashboard', style: TextStyle(color: colorScheme.onSurface)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.settings, color: colorScheme.onSurface),
            title: Text('Settings', style: TextStyle(color: colorScheme.onSurface)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.notifications, color: colorScheme.onSurface),
            title: Text('Notifications', style: TextStyle(color: colorScheme.onSurface)),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.help_outline, color: colorScheme.onSurface),
            title: Text('Help & Support', style: TextStyle(color: colorScheme.onSurface)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.info_outline, color: colorScheme.onSurface),
            title: Text('About', style: TextStyle(color: colorScheme.onSurface)),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: colorScheme.error),
            title: Text('Logout', style: TextStyle(color: colorScheme.error)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDrawer(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMobile = ResponsiveLayout.isMobile(context);

    return Drawer(
      backgroundColor: colorScheme.surface,
      width: isMobile ? double.infinity : 350,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: colorScheme.onSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      'JD',
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'John Doe',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'john.doe@example.com',
                    // PERBAIKAN 2: Ganti withOpacity dengan withValues
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: Icon(Icons.person, color: colorScheme.primary),
                    title: Text('View Profile', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _selectedIndex = 3;
                      });
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.settings, color: colorScheme.primary),
                    title: Text('Settings', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsScreen()),
                      );
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.notifications, color: colorScheme.primary),
                    title: Text('Notifications', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.security, color: colorScheme.primary),
                    title: Text('Privacy & Security', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () => Navigator.pop(context),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.help_outline, color: colorScheme.primary),
                    title: Text('Help & Support', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: colorScheme.primary),
                    title: Text('About', style: TextStyle(color: colorScheme.onSurface)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.logout, color: colorScheme.error),
                  label: Text('Logout', style: TextStyle(color: colorScheme.error)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colorScheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Navigation Item Model
class NavigationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget screen;

  NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.screen,
  });
}

// Screen Components with Responsive Layout
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = ResponsiveLayout.getResponsivePadding(context);
    final crossAxisCount = ResponsiveLayout.getGridCrossAxisCount(context);

    return Container(
      color: colorScheme.surface,
      child: ListView(
        padding: EdgeInsets.all(padding),
        children: [
          Text(
            'Welcome Back!',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Here\'s what\'s happening today',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7), // Fixed
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.5,
            children: [
              _buildCard(
                context,
                'Tasks',
                '12 pending',
                Icons.task_alt,
                colorScheme.primaryContainer,
                colorScheme.onPrimaryContainer,
              ),
              _buildCard(
                context,
                'Messages',
                '5 unread',
                Icons.message,
                colorScheme.secondaryContainer,
                colorScheme.onSecondaryContainer,
              ),
              _buildCard(
                context,
                'Events',
                '3 upcoming',
                Icons.event,
                colorScheme.tertiaryContainer,
                colorScheme.onTertiaryContainer,
              ),
              _buildCard(
                context,
                'Projects',
                '8 active',
                Icons.folder,
                colorScheme.errorContainer,
                colorScheme.onErrorContainer,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Activity',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            5,
            (index) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(Icons.notifications, color: colorScheme.onPrimaryContainer),
                ),
                title: Text('Activity ${index + 1}'),
                subtitle: Text('Description of activity ${index + 1}'),
                trailing: Text('${index + 1}h ago'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, String subtitle,
      IconData icon, Color bgColor, Color textColor) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Card(
      color: bgColor,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Row(
          children: [
            Icon(icon, size: isMobile ? 32 : 40, color: textColor),
            SizedBox(width: isMobile ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7), // Fixed
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: textColor, size: 16),
          ],
        ),
      ),
    );
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = ResponsiveLayout.getResponsivePadding(context);

    return Container(
      color: colorScheme.surface,
      padding: EdgeInsets.all(padding),
      child: Column(
        children: [
          SearchBar(
            hintText: 'Search...',
            leading: const Icon(Icons.search),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 80, color: colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Search Screen',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = ResponsiveLayout.getResponsivePadding(context);
    final crossAxisCount = ResponsiveLayout.getGridCrossAxisCount(context);

    return Container(
      color: colorScheme.surface,
      padding: EdgeInsets.all(padding),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => Card(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, size: 48, color: colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                'Favorite ${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = ResponsiveLayout.getResponsivePadding(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      color: colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 600 : double.infinity),
          child: ListView(
            padding: EdgeInsets.all(padding),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: isDesktop ? 60 : 50,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        'JD',
                        style: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontSize: isDesktop ? 48 : 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'John Doe',
                      style: TextStyle(
                        fontSize: isDesktop ? 28 : 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'john.doe@example.com',
                      style: TextStyle(
                        fontSize: 16,
                        color: colorScheme.onSurface.withValues(alpha: 0.7), // Fixed
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.person, color: colorScheme.primary),
                      title: const Text('Edit Profile'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.settings, color: colorScheme.primary),
                      title: const Text('Settings'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.security, color: colorScheme.primary),
                      title: const Text('Privacy & Security'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.notifications, color: colorScheme.primary),
                      title: const Text('Notifications'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.logout, color: colorScheme.error),
                  title: Text('Logout', style: TextStyle(color: colorScheme.error)),
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Settings Screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = ResponsiveLayout.getResponsivePadding(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        color: colorScheme.surface,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 600 : double.infinity),
            child: ListView(
              padding: EdgeInsets.all(padding),
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: themeNotifier,
                        builder: (context, currentTheme, child) {
                          return Column(
                            children: [
                              RadioListTile<ThemeMode>(
                                // PERBAIKAN 3: Ubah urutan properti agar Widget ada di bawah
                                value: ThemeMode.system,
                                groupValue: currentTheme,
                                onChanged: (ThemeMode? value) {
                                  if (value != null) {
                                    themeNotifier.setThemeMode(value);
                                  }
                                },
                                title: Row(
                                  children: [
                                    Icon(Icons.brightness_auto, color: colorScheme.onSurface),
                                    const SizedBox(width: 12),
                                    const Text('System Default'),
                                  ],
                                ),
                                subtitle: const Text('Follow system theme'),
                              ),
                              const Divider(height: 1),
                              RadioListTile<ThemeMode>(
                                value: ThemeMode.light,
                                groupValue: currentTheme,
                                onChanged: (ThemeMode? value) {
                                  if (value != null) {
                                    themeNotifier.setThemeMode(value);
                                  }
                                },
                                title: Row(
                                  children: [
                                    Icon(Icons.light_mode, color: colorScheme.onSurface),
                                    const SizedBox(width: 12),
                                    const Text('Light Mode'),
                                  ],
                                ),
                                subtitle: const Text('Use light theme'),
                              ),
                              const Divider(height: 1),
                              RadioListTile<ThemeMode>(
                                value: ThemeMode.dark,
                                groupValue: currentTheme,
                                onChanged: (ThemeMode? value) {
                                  if (value != null) {
                                    themeNotifier.setThemeMode(value);
                                  }
                                },
                                title: Row(
                                  children: [
                                    Icon(Icons.dark_mode, color: colorScheme.onSurface),
                                    const SizedBox(width: 12),
                                    const Text('Dark Mode'),
                                  ],
                                ),
                                subtitle: const Text('Use dark theme'),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'About',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.info_outline, color: colorScheme.onSurface),
                        title: const Text('App Version'),
                        trailing: Text(
                          '1.0.0',
                          // PERBAIKAN 2: Ganti withOpacity dengan withValues
                          style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}