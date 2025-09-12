import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _foodTokenController;
  late AnimationController _textController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _foodTokenRotation;
  late Animation<double> _foodTokenScale;
  late Animation<Offset> _textSlide;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();

    // Logo animation controller
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Food token animation controller
    _foodTokenController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Logo animations
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.elasticOut,
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Food token animations
    _foodTokenRotation = Tween<double>(begin: 0.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _foodTokenController,
        curve: Curves.easeInOut,
      ),
    );

    _foodTokenScale = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _foodTokenController,
        curve: Curves.elasticInOut,
      ),
    );

    // Text animations
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutBack,
    ));

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeIn,
      ),
    );

    _startAnimations();
  }

  void _startAnimations() async {
    // Start logo animation
    _logoController.forward();
    
    // Start food token animation after a delay
    await Future.delayed(const Duration(milliseconds: 500));
    _foodTokenController.repeat(reverse: true);
    
    // Start text animation
    await Future.delayed(const Duration(milliseconds: 800));
    _textController.forward();
    
    // Navigate to main app after all animations
    await Future.delayed(const Duration(milliseconds: 4000));
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _foodTokenController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.height < 600;
    final logoSize = isSmallScreen ? 100.0 : 120.0;
    final tokenContainerSize = isSmallScreen ? 160.0 : 200.0;
    
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Top spacer
                          Expanded(
                            flex: 2,
                            child: Container(),
                          ),
                          
                          // Animated logo and food tokens
                          AnimatedBuilder(
                            animation: Listenable.merge([_logoController, _foodTokenController]),
                            builder: (context, child) {
                              return Opacity(
                                opacity: _logoOpacity.value,
                                child: Transform.scale(
                                  scale: _logoScale.value,
                                  child: SizedBox(
                                    width: tokenContainerSize + 40,
                                    height: tokenContainerSize + 40,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Rotating food tokens in background
                                        Transform.rotate(
                                          angle: _foodTokenRotation.value * 3.14159,
                                          child: Transform.scale(
                                            scale: _foodTokenScale.value,
                                            child: _buildFloatingFoodTokens(tokenContainerSize),
                                          ),
                                        ),
                                        
                                        // Main logo
                                        Container(
                                          width: logoSize,
                                          height: logoSize,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(logoSize * 0.25),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.25),
                                                blurRadius: 20,
                                                offset: const Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.restaurant_menu,
                                            size: logoSize * 0.5,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          SizedBox(height: isSmallScreen ? 30 : 40),
                          
                          // Animated text
                          AnimatedBuilder(
                            animation: _textController,
                            builder: (context, child) {
                              return SlideTransition(
                                position: _textSlide,
                                child: Opacity(
                                  opacity: _textOpacity.value,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 32),
                                    child: Column(
                                      children: [
                                        Text(
                                          AppStrings.appName,
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 28 : 32,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            letterSpacing: 1.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: isSmallScreen ? 6 : 8),
                                        Text(
                                          'Digital Food Token System',
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 14 : 16,
                                            color: Colors.white.withOpacity(0.9),
                                            letterSpacing: 0.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          // Middle spacer
                          Expanded(
                            flex: 3,
                            child: Container(),
                          ),
                          
                          // Loading indicator
                          AnimatedBuilder(
                            animation: _textController,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _textOpacity.value,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: isSmallScreen ? 30 : 50),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: isSmallScreen ? 25 : 30,
                                        height: isSmallScreen ? 25 : 30,
                                        child: const CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          strokeWidth: 3,
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 12 : 16),
                                      Text(
                                        'Loading...',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: isSmallScreen ? 12 : 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingFoodTokens(double containerSize) {
    final tokenSize = containerSize < 180 ? 35.0 : 40.0;
    final positions = _getResponsiveTokenPositions(containerSize);
    
    // Use icons instead of emoji for better web compatibility
    final foodIcons = [
      Icons.restaurant,
      Icons.local_pizza,
      Icons.lunch_dining,
      Icons.ramen_dining,
      Icons.eco,
      Icons.breakfast_dining,
    ];
    
    return SizedBox(
      width: containerSize,
      height: containerSize,
      child: Stack(
        children: [
          // Food token 1
          Positioned(
            top: positions['top1']!,
            right: positions['right1']!,
            child: _buildFoodTokenWithIcon(foodIcons[0], 0.0, tokenSize),
          ),
          // Food token 2
          Positioned(
            bottom: positions['bottom1']!,
            left: positions['left1']!,
            child: _buildFoodTokenWithIcon(foodIcons[1], 0.5, tokenSize),
          ),
          // Food token 3
          Positioned(
            top: positions['top2']!,
            left: positions['left2']!,
            child: _buildFoodTokenWithIcon(foodIcons[2], 1.0, tokenSize),
          ),
          // Food token 4
          Positioned(
            bottom: positions['bottom2']!,
            right: positions['right2']!,
            child: _buildFoodTokenWithIcon(foodIcons[3], 1.5, tokenSize),
          ),
          // Food token 5
          Positioned(
            top: positions['top3']!,
            right: positions['right3']!,
            child: _buildFoodTokenWithIcon(foodIcons[4], 0.3, tokenSize),
          ),
          // Food token 6
          Positioned(
            bottom: positions['bottom3']!,
            left: positions['left3']!,
            child: _buildFoodTokenWithIcon(foodIcons[5], 0.8, tokenSize),
          ),
        ],
      ),
    );
  }

  Map<String, double> _getResponsiveTokenPositions(double containerSize) {
    final margin = containerSize * 0.1;
    final midPoint = containerSize * 0.4;
    
    return {
      'top1': margin,
      'right1': margin,
      'bottom1': margin,
      'left1': margin,
      'top2': margin,
      'left2': margin,
      'bottom2': margin,
      'right2': margin,
      'top3': midPoint,
      'right3': margin * 0.5,
      'bottom3': midPoint,
      'left3': margin * 0.5,
    };
  }

  Widget _buildFoodToken(String emoji, double delay, double size) {
    return AnimationLimiter(
      child: AnimationConfiguration.staggeredList(
        position: 0,
        delay: Duration(milliseconds: (delay * 500).round()),
        child: SlideAnimation(
          verticalOffset: 30.0,
          child: FadeInAnimation(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(size / 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: TextStyle(fontSize: size * 0.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFoodTokenWithIcon(IconData icon, double delay, double size) {
    return AnimationLimiter(
      child: AnimationConfiguration.staggeredList(
        position: 0,
        delay: Duration(milliseconds: (delay * 500).round()),
        child: SlideAnimation(
          verticalOffset: 30.0,
          child: FadeInAnimation(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(size / 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: size * 0.5,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
