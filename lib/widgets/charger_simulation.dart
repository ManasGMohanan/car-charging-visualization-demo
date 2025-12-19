import 'package:flutter/material.dart';
import 'cable_painter.dart';
import 'charging_ring.dart';
import 'charging_control_panel.dart';

class ChargerSimulation extends StatelessWidget {
  final bool isCharging;

  const ChargerSimulation({super.key, required this.isCharging});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Content Wrapper for Scaling
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.fitWidth, // Changed to fitWidth to fill screen width
            alignment: Alignment.topCenter, // Ensure top alignment
            child: SizedBox(
              width: 500, // Increased width to accommodate control panel
              height: 500,
              child: Stack(
                clipBehavior: Clip.none, // Allow content to overflow/not clip
                children: [
                  // Background Image
                  if (isCharging)
                    Positioned.fill(
                      child: Transform.translate(
                        offset: const Offset(20, -90),
                        child: Image.asset(
                          'assets/images/charging_green_bg_1.5x.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                  // Control Panel (Left)
                  const Positioned(
                    left: 15,
                    top: 10, // Vertically centered roughly
                    child: ChargingControlPanel(),
                  ),

                  // Cable
                  Positioned.fill(child: CablePainter(isCharging: isCharging)),

                  // Charger (Shifted Right)
                  const Positioned(
                    left: 90, // Shifted right by 100
                    top: 50,
                    width: 180,
                    height: 300,
                    child: _ChargerImage(),
                  ),

                  // Car (Right) - Remains at right edge
                  Positioned(
                    right: 1,
                    top: 100,
                    width: 220,
                    height: 300,
                    child: _CarAssembly(isCharging: isCharging),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChargerImage extends StatelessWidget {
  const _ChargerImage();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [Image.asset('assets/images/charger.png', fit: BoxFit.contain)],
    );
  }
}

class _CarAssembly extends StatelessWidget {
  final bool isCharging;

  const _CarAssembly({required this.isCharging});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset('assets/images/car.png', fit: BoxFit.contain),

        // Charging Port Ring
        Positioned(
          left: 35,
          top: 78,
          child: ChargingRing(
            isCharging: isCharging,
          ), // incorrectly hardcoded to true previously
        ),

        // Connector
        Positioned(
          left: 47,
          top: 85,
          width: 40,
          child: Transform.rotate(
            angle: -0.05, // Less rotation, more vertical
            child: Image.asset(
              'assets/images/connector.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}
