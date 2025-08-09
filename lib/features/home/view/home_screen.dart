import 'package:flutter/material.dart';
import 'package:mahallak_pos/features/customers/view/screens/customers_screen.dart';
import 'package:mahallak_pos/features/invoices/view/invoices_screen.dart';
import 'package:mahallak_pos/features/returns/view/returns_screen.dart';
import 'package:mahallak_pos/features/sales/view/sales_screen.dart';
import 'package:mahallak_pos/features/stock/view/stock_screen.dart';
import 'package:mahallak_pos/features/supplier/view/screens/suppliers_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader()),
                    SliverPadding(
                      padding: const EdgeInsets.all(20.0),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.1,
                            ),
                        delegate: SliverChildListDelegate(_buildTiles()),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Colors.blue.shade600, Colors.purple.shade500],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade200.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.store_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إدارة محلك',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'نظام إدارة متكامل لمتجرك',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTiles() {
    final tiles = [
      _TileData(
        icon: Icons.inventory_2_rounded,
        title: 'إدارة المخزون',
        subtitle: 'تتبع المنتجات والكميات',
        gradient: [Colors.blue.shade400, Colors.blue.shade600],
        onTap: () => _navigateToScreen(context, const StockScreen()),
      ),
      _TileData(
        icon: Icons.point_of_sale_rounded,
        title: 'البيع',
        subtitle: 'معالجة المبيعات',
        gradient: [Colors.green.shade400, Colors.green.shade600],
        onTap: () => _navigateToScreen(context, const SalesScreen()),
      ),
      _TileData(
        icon: Icons.receipt_long_rounded,
        title: 'الفواتير',
        subtitle: 'إدارة الفواتير',
        gradient: [Colors.orange.shade400, Colors.orange.shade600],
        onTap: () => _navigateToScreen(context, const InvoicesScreen()),
      ),
      _TileData(
        icon: Icons.assignment_returned_rounded,
        title: 'المرتجعات',
        subtitle: 'معالجة المرتجعات',
        gradient: [Colors.indigo.shade400, Colors.indigo.shade600],
        onTap: () => _navigateToScreen(context, const ReturnsScreen()),
      ),
      _TileData(
        icon: Icons.people_rounded,
        title: 'العملاء',
        subtitle: 'إدارة قاعدة العملاء',
        gradient: [Colors.red.shade400, Colors.red.shade600],
        onTap: () => _navigateToScreen(context, CustomersScreen()),
      ),
      _TileData(
        icon: Icons.local_shipping_rounded,
        title: 'الموردين',
        subtitle: 'إدارة الموردين',
        gradient: [Colors.teal.shade400, Colors.teal.shade600],
        onTap: () => _navigateToScreen(context, SuppliersScreen()),
      ),
      _TileData(
        icon: Icons.analytics_rounded,
        title: 'التقارير',
        subtitle: 'تقارير وإحصائيات',
        gradient: [Colors.cyan.shade400, Colors.cyan.shade600],
        onTap: () => _showComingSoon(context),
      ),
      _TileData(
        icon: Icons.settings_rounded,
        title: 'الإعدادات',
        subtitle: 'إعدادات النظام',
        gradient: [Colors.purple.shade400, Colors.purple.shade600],
        onTap: () => _showComingSoon(context),
      ),
    ];

    return tiles.asMap().entries.map((entry) {
      final index = entry.key;
      final tile = entry.value;
      return AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          final animationDelay = index * 0.1;
          final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(
                animationDelay,
                0.8 + animationDelay,
                curve: Curves.elasticOut,
              ),
            ),
          );

          return Transform.scale(
            scale: animation.value,
            child: _EnhancedHomeTile(
              icon: tile.icon,
              title: tile.title,
              subtitle: tile.subtitle,
              gradient: tile.gradient,
              onTap: tile.onTap,
            ),
          );
        },
      );
    }).toList();
  }

  void _navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.construction, color: Colors.orange),
                SizedBox(width: 8),
                Text('قريباً'),
              ],
            ),
            content: const Text('هذه الميزة قيد التطوير وستكون متاحة قريباً!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ],
          ),
    );
  }
}

class _TileData {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _TileData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });
}

class _EnhancedHomeTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _EnhancedHomeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_EnhancedHomeTile> createState() => _EnhancedHomeTileState();
}

class _EnhancedHomeTileState extends State<_EnhancedHomeTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );

    _elevationAnimation = Tween<double>(begin: 8.0, end: 16.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _hoverController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTap: widget.onTap,
            onTapDown: (_) => _hoverController.forward(),
            onTapUp: (_) => _hoverController.reverse(),
            onTapCancel: () => _hoverController.reverse(),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.gradient,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: widget.gradient.first.withOpacity(0.3),
                    blurRadius: _elevationAnimation.value,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: widget.onTap,
                  splashColor: Colors.white.withOpacity(0.2),
                  highlightColor: Colors.white.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            widget.icon,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
