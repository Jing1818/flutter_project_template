import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:math';
import 'package:shared/shared.dart';

enum PinMode { set, verify, disable }

class PinCodePage extends StatefulWidget {
  final PinMode mode;
  final VoidCallback? onSuccess;
  final bool canCancel;

  const PinCodePage({
    super.key,
    required this.mode,
    this.onSuccess,
    this.canCancel = true,
  });

  @override
  State<PinCodePage> createState() => _PinCodePageState();
}

class _PinCodePageState extends State<PinCodePage> {
  String _title = "请绘制解锁图案";
  bool _isConfirming = false;
  String _firstPattern = "";

  // Custom Gesture State
  final List<int> _selectedPoints = [];
  Offset? _currentDragPos;
  bool _isError = false;
  final double _dotRadius = 30.0; // Touch radius

  // Layout
  final GlobalKey _gridKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _updateTitle();
  }

  void _updateTitle() {
    setState(() {
      if (widget.mode == PinMode.set) {
        _title = _isConfirming ? "请再次绘制图案进行确认" : "请绘制解锁图案";
      } else if (widget.mode == PinMode.verify) {
        _title = "请绘制图案解锁";
      } else {
        _title = "请绘制原图案以关闭";
      }
    });
  }

  void _onPanStart(DragStartDetails details) {
    _handleTouch(details.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    _handleTouch(details.localPosition);
  }

  void _onPanEnd(DragEndDetails details) {
    _currentDragPos = null;
    if (_selectedPoints.isNotEmpty) {
      _handlePattern(_selectedPoints);
    }
    setState(() {}); // Rebuild to clear drag line if needed
  }

  void _handleTouch(Offset localPosition) {
    if (_isError) return; // Ignore input during error state

    setState(() {
      _currentDragPos = localPosition;
    });

    const double areaSize = 300.0;
    const double cellSize = areaSize / 3;

    // Check bounds
    if (localPosition.dx < 0 ||
        localPosition.dx > areaSize ||
        localPosition.dy < 0 ||
        localPosition.dy > areaSize) {
      return;
    }

    int col = (localPosition.dx / cellSize).floor();
    int row = (localPosition.dy / cellSize).floor();
    int index = row * 3 + col;

    if (index >= 0 && index <= 8) {
      // Calculate center of this cell
      double centerX = col * cellSize + cellSize / 2;
      double centerY = row * cellSize + cellSize / 2;

      // Check distance to center (touch sensitivity)
      double dist = sqrt(pow(localPosition.dx - centerX, 2) +
          pow(localPosition.dy - centerY, 2));

      if (dist <= _dotRadius) {
        if (!_selectedPoints.contains(index)) {
          // Add point
          setState(() {
            _selectedPoints.add(index);
          });
          HapticFeedback.selectionClick(); 
        }
      }
    }
  }

  Future<void> _handlePattern(List<int> result) async {
    if (result.length < 4) {
      _triggerError("连接点数不能少于4个");
      return;
    }

    final currentPattern = result.join(',');
    final prefs = await SharedPreferences.getInstance();

    if (widget.mode == PinMode.set) {
      if (!_isConfirming) {
        // First pattern
        setState(() {
          _firstPattern = currentPattern;
          _isConfirming = true;
          _updateTitle();
          _clearPattern();
        });
        _showInfo("请再次绘制以确认");
      } else {
        // Confirm pattern
        if (currentPattern == _firstPattern) {
          // Success
          await prefs.setString('privacy_pattern', currentPattern);
          await prefs.setBool('is_privacy_lock_enabled', true);

          if (mounted) {
            _showSuccess("手势密码设置成功");
            await Future.delayed(const Duration(milliseconds: 500));
            if (widget.onSuccess != null) {
              widget.onSuccess!();
            } else {
              Navigator.pop(context, true);
            }
          }
        } else {
          _triggerError("两次绘制不一致，请重试", resetConfirm: true);
        }
      }
    } else {
      // Verify or Disable
      final savedPattern = prefs.getString('privacy_pattern');

      if (savedPattern == currentPattern) {
        if (widget.mode == PinMode.disable) {
          await prefs.remove('privacy_pattern');
          await prefs.setBool('is_privacy_lock_enabled', false);
          _showSuccess("手势密码已关闭");
        } else {
          _showSuccess("验证成功");
        }

        if (mounted) {
          await Future.delayed(const Duration(milliseconds: 500));
          if (widget.onSuccess != null) {
            widget.onSuccess!();
          } else {
            Navigator.pop(context, true);
          }
        }
      } else {
        _triggerError("图案错误");
      }
    }
  }

  void _triggerError(String message, {bool resetConfirm = false}) {
    setState(() {
      _isError = true;
    });
    _showError(message);

    // Clear after delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isError = false;
          _clearPattern();
          if (resetConfirm) {
            _isConfirming = false;
            _firstPattern = "";
            _updateTitle();
          }
        });
      }
    });
  }

  void _clearPattern() {
    _selectedPoints.clear();
    _currentDragPos = null;
  }

  void _showInfo(String message) {
    ToastUtils.showInfo(context, message);
  }

  void _showError(String message) {
    ToastUtils.showTopError(context, message);
  }

  void _showSuccess(String message) {
    ToastUtils.showSuccess(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final primaryColor = theme.primaryColor;
    final textPrimary = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return PopScope(
      canPop: widget.canCancel,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !widget.canCancel) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: textPrimary),
            onPressed: () {
              if (widget.canCancel) {
                Navigator.pop(context);
              } else {
                SystemNavigator.pop();
              }
            },
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 40),
            HugeIcon(
              icon: HugeIcons.strokeRoundedLockKey,
              size: 48,
              color: primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              _title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const Spacer(),

            // Custom Gesture Password Widget
            Center(
              child: GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                child: CustomPaint(
                  key: _gridKey,
                  size: const Size(300, 300),
                  painter: _GesturePainter(
                    selectedPoints: _selectedPoints,
                    currentDragPos: _currentDragPos,
                    primaryColor: primaryColor,
                    errorColor: Colors.redAccent,
                    dotColor: textPrimary.withOpacity(0.2), // Unselected
                    isError: _isError,
                  ),
                ),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _GesturePainter extends CustomPainter {
  final List<int> selectedPoints;
  final Offset? currentDragPos;
  final Color primaryColor;
  final Color errorColor;
  final Color dotColor;
  final bool isError;

  _GesturePainter({
    required this.selectedPoints,
    this.currentDragPos,
    required this.primaryColor,
    required this.errorColor,
    required this.dotColor,
    required this.isError,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cellSize = size.width / 3;
    const double dotRadius = 8.0; // Inner solid dot radius
    const double hollowRadius = 30.0; // Outer hollow circle radius

    final Paint linePaint = Paint()
      ..color = isError ? errorColor : primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final Paint dotPaint = Paint()..style = PaintingStyle.fill;

    final Paint hollowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 1. Draw Lines
    if (selectedPoints.isNotEmpty) {
      final Path path = Path();
      Offset startPos = _getCenter(selectedPoints[0], cellSize);
      path.moveTo(startPos.dx, startPos.dy);

      for (int i = 1; i < selectedPoints.length; i++) {
        Offset pos = _getCenter(selectedPoints[i], cellSize);
        path.lineTo(pos.dx, pos.dy);
      }

      if (currentDragPos != null && !isError) {
        path.lineTo(currentDragPos!.dx, currentDragPos!.dy);
      }

      canvas.drawPath(path, linePaint);
    }

    // 2. Draw Dots
    for (int i = 0; i < 9; i++) {
      Offset center = _getCenter(i, cellSize);
      bool isSelected = selectedPoints.contains(i);
      Color color =
          isError ? errorColor : (isSelected ? primaryColor : dotColor);

      if (isSelected || isError && selectedPoints.contains(i)) {
        // Draw Outer Hollow Circle
        hollowPaint.color = color;
        canvas.drawCircle(center, hollowRadius, hollowPaint);

        // Draw Inner Solid Dot
        dotPaint.color = color;
        canvas.drawCircle(center, dotRadius, dotPaint);
      } else {
        dotPaint.color = dotColor;
        canvas.drawCircle(center, dotRadius, dotPaint);
      }
    }
  }

  Offset _getCenter(int index, double cellSize) {
    int col = index % 3;
    int row = index ~/ 3;
    return Offset(
      col * cellSize + cellSize / 2,
      row * cellSize + cellSize / 2,
    );
  }

  @override
  bool shouldRepaint(covariant _GesturePainter oldDelegate) {
    return oldDelegate.selectedPoints != selectedPoints ||
        oldDelegate.currentDragPos != currentDragPos ||
        oldDelegate.isError != isError;
  }
}
