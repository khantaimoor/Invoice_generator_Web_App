import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:invoice_generator_app/core/theme/app_theme.dart';
import 'package:invoice_generator_app/core/utils/page_transitions.dart';
import 'package:invoice_generator_app/features/invoice/presentation/screens/invoice_details_screen.dart';
import 'package:invoice_generator_app/features/invoice/presentation/screens/saved_invoices_screen.dart';

class AnimatedHomeScreen extends StatefulWidget {
  const AnimatedHomeScreen({super.key});

  @override
  State<AnimatedHomeScreen> createState() => _AnimatedHomeScreenState();
}

class _AnimatedHomeScreenState extends State<AnimatedHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _rotateAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withValues(alpha: 0.8),
              AppTheme.secondaryColor,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 24.0 : 48.0,
                vertical: 32.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: size.height - 64, // Subtract vertical padding
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: isSmallScreen ? 20 : 40),

                    // Animated Icon with Circular Background
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Transform.rotate(
                            angle: _rotateAnimation.value * 0.5,
                            child: Container(
                              width: isSmallScreen ? 160 : 200,
                              height: isSmallScreen ? 160 : 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: isSmallScreen ? 120 : 150,
                                  height: isSmallScreen ? 120 : 150,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: Icon(
                                    Icons.receipt_long_rounded,
                                    size: isSmallScreen ? 60 : 80,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: isSmallScreen ? 40 : 60),

                    // Title
                    Text(
                      'Invoice Generator',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 32 : 40,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),

                    SizedBox(height: isSmallScreen ? 16 : 24),

                    // Subtitle
                    Text(
                      'Create professional invoices\nwith just a few taps',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: isSmallScreen ? 16 : 18,
                            height: 1.5,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),

                    SizedBox(height: isSmallScreen ? 40 : 60),

                    // Features
                    _FeatureRow(
                      icon: Icons.flash_on,
                      text: 'Quick & Easy',
                      isSmall: isSmallScreen,
                    )
                        .animate()
                        .fadeIn(delay: 900.ms, duration: 400.ms)
                        .slideX(begin: -0.2, end: 0),

                    SizedBox(height: isSmallScreen ? 12 : 16),

                    _FeatureRow(
                      icon: Icons.palette,
                      text: 'Beautiful Design',
                      isSmall: isSmallScreen,
                    )
                        .animate()
                        .fadeIn(delay: 1100.ms, duration: 400.ms)
                        .slideX(begin: -0.2, end: 0),

                    SizedBox(height: isSmallScreen ? 12 : 16),

                    _FeatureRow(
                      icon: Icons.download,
                      text: 'Export to PDF',
                      isSmall: isSmallScreen,
                    )
                        .animate()
                        .fadeIn(delay: 1300.ms, duration: 400.ms)
                        .slideX(begin: -0.2, end: 0),

                    SizedBox(height: isSmallScreen ? 40 : 60),

                    // CTA Button
                    SizedBox(
                      width: isSmallScreen ? double.infinity : 300,
                      height: isSmallScreen ? 56 : 64,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            AppPageTransitions.scaleAndFade(
                              const InvoiceDetailsScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primaryColor,
                          elevation: 8,
                          shadowColor: Colors.black.withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_circle_outline, size: 28),
                            const SizedBox(width: 12),
                            Text(
                              'Create New Invoice',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 18 : 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 1500.ms, duration: 600.ms).scale(
                        begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),

                    SizedBox(height: isSmallScreen ? 16 : 20),

                    // View Saved Invoices Button
                    SizedBox(
                      width: isSmallScreen ? double.infinity : 300,
                      height: isSmallScreen ? 52 : 60,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            AppPageTransitions.slideFromRight(
                              const SavedInvoicesScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.folder_outlined, size: 24),
                            const SizedBox(width: 12),
                            Text(
                              'View Saved Invoices',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 16 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 1700.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),

                    SizedBox(height: isSmallScreen ? 24 : 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isSmall;

  const _FeatureRow({
    required this.icon,
    required this.text,
    required this.isSmall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 20 : 24,
        vertical: isSmall ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: isSmall ? 24 : 28,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 16 : 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
