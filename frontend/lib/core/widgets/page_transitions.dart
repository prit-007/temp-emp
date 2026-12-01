import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PageTransitions {
  static const _duration = Duration(milliseconds: 350);
  static const _curve = Curves.easeInOutCubic;

  static Route<T> fadeThrough<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: _curve).animate(animation),
          child: child,
        );
      },
      transitionDuration: _duration,
    );
  }

  static Route<T> slideRight<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(-1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: _curve));

        return SlideTransition(position: offsetAnimation, child: child);
      },
      transitionDuration: _duration,
    );
  }

  static Route<T> slideUp<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: _curve));

        return SlideTransition(position: offsetAnimation, child: child);
      },
      transitionDuration: _duration,
    );
  }

  static Route<T> scale<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final scaleAnimation = Tween<double>(
          begin: 0.9,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: _curve));

        return ScaleTransition(scale: scaleAnimation, child: child);
      },
      transitionDuration: _duration,
    );
  }

  static Route<T> fadeScale<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: _curve));

        final scaleAnimation = Tween<double>(
          begin: 0.95,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: _curve));

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(scale: scaleAnimation, child: child),
        );
      },
      transitionDuration: _duration,
    );
  }
}

extension PageTransitionExtension on BuildContext {
  Future<T?> pushSlideRight<T>(Widget page) {
    return Navigator.of(this).push(PageTransitions.slideRight(page));
  }

  Future<T?> pushSlideUp<T>(Widget page) {
    return Navigator.of(this).push(PageTransitions.slideUp(page));
  }

  Future<T?> pushFadeThrough<T>(Widget page) {
    return Navigator.of(this).push(PageTransitions.fadeThrough(page));
  }

  Future<T?> pushFadeScale<T>(Widget page) {
    return Navigator.of(this).push(PageTransitions.fadeScale(page));
  }

  Future<T?> pushScale<T>(Widget page) {
    return Navigator.of(this).push(PageTransitions.scale(page));
  }
}
