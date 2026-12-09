import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectionStatusIndicator extends StatefulWidget {
  const ConnectionStatusIndicator({
    super.key,
    this.offlineText = 'No Internet Connection',
    this.onlineText = 'Back Online',
    this.onlineHideDuration = const Duration(seconds: 3),
    this.autoHide = false,
    this.initialConnectivityCheck,
    this.connectivityStream,
    this.hasInternetConnection,
  });

  final String offlineText;
  final String onlineText;
  final Duration onlineHideDuration;
  final bool autoHide;
  final Future<List<ConnectivityResult>> Function()? initialConnectivityCheck;
  final Stream<List<ConnectivityResult>>? connectivityStream;
  final Future<bool> Function()? hasInternetConnection;

  @override
  State<ConnectionStatusIndicator> createState() =>
      _ConnectionStatusIndicatorState();
}

class _ConnectionStatusIndicatorState extends State<ConnectionStatusIndicator>
    with SingleTickerProviderStateMixin {
  bool _isDeviceConnected = true;
  late bool _isVisible = widget.autoHide;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _timer;

  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 350),
    vsync: this,
  );

  late final Animation<Offset> _offsetAnimation = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.fastEaseInToSlowEaseOut),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onAnimationStatusChanged);
    final check =
        widget.initialConnectivityCheck ?? Connectivity().checkConnectivity;
    final stream =
        widget.connectivityStream ?? Connectivity().onConnectivityChanged;

    if (widget.autoHide) {
      _controller.forward();
      _scheduleHide();
    }
    check().then(_updateConnectivity);
    _subscription = stream.listen(_updateConnectivity);
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        mounted &&
        (_isDeviceConnected || widget.autoHide) &&
        _isVisible) {
      setState(() {
        _isVisible = false;
      });
    }
  }

  Future<void> _updateConnectivity(List<ConnectivityResult> result) async {
    final bool isConnected;
    if (result.isEmpty || result.every((r) => r == ConnectivityResult.none)) {
      isConnected = false;
    } else if (widget.hasInternetConnection != null) {
      isConnected = await widget.hasInternetConnection!();
    } else if (kIsWeb) {
      // On Flutter Web, raw TCP sockets used by InternetConnectionChecker
      // are unsupported and fail. connectivity_plus checks navigator.onLine.
      isConnected = true;
    } else {
      isConnected = await InternetConnectionChecker().hasConnection;
    }

    if (!mounted) return;

    if (_isDeviceConnected != isConnected) {
      _timer?.cancel();
      setState(() {
        _isDeviceConnected = isConnected;
        _isVisible = true;
      });

      if (widget.autoHide || isConnected) {
        _scheduleHide();
      }

      if (!_controller.isCompleted) {
        await _controller.forward();
      }
    }
  }

  void _scheduleHide() {
    _timer?.cancel();
    _timer = Timer(widget.onlineHideDuration, () {
      if (mounted) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onAnimationStatusChanged)
      ..dispose();
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        _isDeviceConnected ? const Color(0xFF16A34A) : const Color(0xFFD92D20);

    return IgnorePointer(
      ignoring: !_isVisible,
      child: Offstage(
        offstage: !_isVisible,
        child: SlideTransition(
          position: _offsetAnimation,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: backgroundColor.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isDeviceConnected
                            ? Icons.wifi_rounded
                            : Icons.wifi_off_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isDeviceConnected
                            ? widget.onlineText
                            : widget.offlineText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
