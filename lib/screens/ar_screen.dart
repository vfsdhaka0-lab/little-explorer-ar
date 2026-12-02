
import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/anchor_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

class ARScreen extends StatefulWidget {
  const ARScreen({super.key});

  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;

  ARNode? lionNode;
  ARPlaneAnchor? lionAnchor;

  String message = 'Move your phone slowly to scan a table or floor.';

  bool isPlacing = false;

  void onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arAnchorManager = anchorManager;

    sessionManager.onInitialize(
      showFeaturePoints: true,
      showPlanes: true,
      showWorldOrigin: false,
      handleTaps: true,
    );

    objectManager.onInitialize();

    sessionManager.onPlaneOrPointTap = onPlaneTapped;
  }

  Future<void> onPlaneTapped(
    List<ARHitTestResult> hits,
  ) async {
    if (isPlacing || lionNode != null) return;

    final planeHits = hits.where(
      (hit) => hit.type == ARHitTestResultType.plane,
    );

    if (planeHits.isEmpty) {
      if (mounted) {
        setState(() {
          message = 'No surface found. Scan the floor or table again.';
        });
      }
      return;
    }

    isPlacing = true;

    if (mounted) {
      setState(() {
        message = 'Placing your lion...';
      });
    }

    try {
      final hit = planeHits.first;

      final anchor = ARPlaneAnchor(
        transformation: hit.worldTransform,
      );

      final anchorAdded =
          await arAnchorManager!.addAnchor(anchor);

      if (anchorAdded != true) {
        throw Exception('Could not create surface anchor.');
      }

      lionAnchor = anchor;

      final node = ARNode(
        type: NodeType.localGLB,
        uri: 'assets/models/lion.glb',
        scale: vector.Vector3(0.2, 0.2, 0.2),
        position: vector.Vector3(0.0, 0.0, 0.0),
        rotation: vector.Vector4(1.0, 0.0, 0.0, 0.0),
      );

      final nodeAdded = await arObjectManager!.addNode(
        node,
        planeAnchor: anchor,
      );

      if (nodeAdded != true) {
        await arAnchorManager!.removeAnchor(anchor);
        lionAnchor = null;
        throw Exception('Could not load the lion model.');
      }

      lionNode = node;

      if (mounted) {
        setState(() {
          message = 'Meet Leo the Lion! 🦁';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          message = 'Could not place lion. Please try again.';
        });
      }
    } finally {
      isPlacing = false;
    }
  }

  Future<void> removeLion() async {
    if (lionNode != null) {
      await arObjectManager?.removeNode(lionNode!);
      lionNode = null;
    }

    if (lionAnchor != null) {
      await arAnchorManager?.removeAnchor(lionAnchor!);
      lionAnchor = null;
    }

    if (mounted) {
      setState(() {
        message = 'Scan a surface and tap to place Leo again.';
      });
    }
  }

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meet Leo the Lion 🦁'),
        backgroundColor: const Color(0xFF7655D9),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          ARView(
            onARViewCreated: onARViewCreated,
            planeDetectionConfig:
                PlaneDetectionConfig.horizontalAndVertical,
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 25,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (lionNode != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: removeLion,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Place Lion Again'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
