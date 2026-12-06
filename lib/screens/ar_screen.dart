
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:ar_flutter_plugin_plus/widgets/ar_view.dart';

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

  bool placing = false;
  bool showLearningCard = false;

  String message =
      'Move your phone slowly to find a flat surface.';

  String selectedAnimal = 'lion';

  // Child-friendly target heights.
  // Giraffe target height: approximately 2 metres.
  // Scale factors use the previously inspected GLB dimensions.

  static const Map<String, double> animalScales = {
    'lion': 0.566,
    'elephant': 0.472,
    'tiger': 0.700,
    'giraffe': 1.048,
    'dinosaur': 0.259,
  };

  // Giraffe model origin is approximately at its centre.
  // Other models use their existing bottom-origin placement.

  static const Map<String, double> animalGroundOffsets = {
    'lion': 0.0,
    'elephant': 0.0,
    'tiger': 0.0,
    'giraffe': 0.995,
    'dinosaur': 0.0,
  };

  final Map<String, String> animals = {
    'lion': 'Lion',
    'elephant': 'Elephant',
    'tiger': 'Tiger',
    'giraffe': 'Giraffe',
    'dinosaur': 'Dinosaur',
  };

  final Map<String, Map<String, String>> animalInfo = {
    'lion': {
      'emoji': '🦁',
      'subtitle': 'African Lion',
      'habitat': 'Savannas and grasslands of Africa',
      'food': 'Meat, including zebras and other animals.',
      'fact':
          'Lions are social animals that live in groups called prides.',
    },
    'elephant': {
      'emoji': '🐘',
      'subtitle': 'The Gentle Giant',
      'habitat': 'African and Asian forests and grasslands',
      'food': 'Grass, leaves, bark and fruit.',
      'fact':
          'An elephant uses its trunk to smell, drink and pick up food.',
    },
    'tiger': {
      'emoji': '🐅',
      'subtitle': 'The Striped Hunter',
      'habitat': 'Forests, grasslands and wetlands in Asia',
      'food': 'Meat, including deer and wild pigs.',
      'fact':
          'Every tiger has a unique pattern of stripes.',
    },
    'giraffe': {
      'emoji': '🦒',
      'subtitle': 'The Tallest Land Animal',
      'habitat': 'African savannas and open woodlands',
      'food': 'Leaves, especially from acacia trees.',
      'fact':
          'A giraffe is the tallest living land animal.',
    },
    'dinosaur': {
      'emoji': '🦖',
      'subtitle': 'Prehistoric Animal',
      'habitat': 'Many different habitats around the world',
      'food':
          'Some dinosaurs ate plants, while others ate meat.',
      'fact':
          'Most dinosaurs lived millions of years ago. Birds are living descendants of theropod dinosaurs.',
    },
  };

  Future<String> _copyModel(String animal) async {
    final directory = await getApplicationDocumentsDirectory();

    final modelFile = File(
      '${directory.path}/$animal.glb',
    );

    if (!await modelFile.exists()) {
      final data = await rootBundle.load(
        'assets/models/$animal.glb',
      );

      await modelFile.writeAsBytes(
        data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        ),
        flush: true,
      );
    }

    return modelFile.path;
  }

  Widget _learningCard() {
    final info = animalInfo[selectedAnimal]!;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF30243D).withValues(alpha: 0.92),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.3,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'ANIMAL FIELD GUIDE',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close learning card',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    setState(() {
                      showLearningCard = false;
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  info['emoji']!,
                  style: const TextStyle(fontSize: 30),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        animals[selectedAnimal]!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        info['subtitle']!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _cardDivider(),
            _cardInfo(
              Icons.public,
              'HABITAT',
              info['habitat']!,
            ),
            _cardDivider(),
            _cardInfo(
              Icons.restaurant,
              'FOOD',
              info['food']!,
            ),
            _cardDivider(),
            _cardInfo(
              Icons.lightbulb_outline,
              'FUN FACT',
              info['fact']!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 1,
        color: Colors.white.withValues(alpha: 0.22),
      ),
    );
  }

  Widget _cardInfo(
    IconData icon,
    String heading,
    String description,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 19,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arAnchorManager = anchorManager;

    sessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: false,
      showWorldOrigin: false,
      handleTaps: true,
    );

    // Use native Android model scale factor 1.0.
    objectManager.onInitialize(
      androidScaleFactor: 1.0,
    );

    sessionManager.onPlaneOrPointTap = _onPlaneTapped;
  }

  Future<void> _onPlaneTapped(
    List<ARHitTestResult> hits,
  ) async {
    if (placing) return;

    final planeHits = hits.where(
      (hit) => hit.type == ARHitTestResultType.plane,
    );

    if (planeHits.isEmpty) {
      if (mounted) {
        setState(() {
          message =
              'No flat surface found. Move your phone and try again.';
        });
      }
      return;
    }

    setState(() {
      placing = true;
      message = 'Placing ${animals[selectedAnimal]}...';
    });

    try {
      final modelPath = await _copyModel(selectedAnimal);

      final hit = planeHits.first;

      final anchor = ARPlaneAnchor(
        transformation: hit.worldTransform,
      );

      final anchorAdded =
          await arAnchorManager!.addAnchor(anchor);

      if (anchorAdded != true) {
        throw Exception('Could not create surface anchor.');
      }

      final modelScale = animalScales[selectedAnimal]!;

      final verticalOffset =
          animalGroundOffsets[selectedAnimal]!;

      final animalNode = ARNode(
        type: NodeType.fileSystemAppFolderGLB,
        uri: modelPath,
        scale: vector.Vector3(
          modelScale,
          modelScale,
          modelScale,
        ),
        position: vector.Vector3(
          0.0,
          verticalOffset,
          0.0,
        ),
        rotation: vector.Vector4(
          0.0,
          1.0,
          0.0,
          3.14159265359,
        ),
      );

      final nodeAdded = await arObjectManager!.addNode(
        animalNode,
        planeAnchor: anchor,
      );

      if (nodeAdded != true) {
        await arAnchorManager!.removeAnchor(anchor);
        throw Exception('Could not place the animal model.');
      }

      if (mounted) {
        setState(() {
          message =
              '${animals[selectedAnimal]} placed! Choose another animal or tap another surface.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          message = 'Could not place animal: $error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          placing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Animal Learning'),
      ),
      body: Stack(
        children: [
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig:
                PlaneDetectionConfig.horizontal,
          ),

          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedAnimal,
                          isExpanded: true,
                          items: animals.entries.map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: placing
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedAnimal = value;
                                      message =
                                          'Selected ${animals[value]}. Tap a flat surface to place it.';
                                    });
                                  }
                                },
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: showLearningCard
                          ? 'Hide learning card'
                          : 'Show learning card',
                      onPressed: () {
                        setState(() {
                          showLearningCard = !showLearningCard;
                        });
                      },
                      icon: Icon(
                        showLearningCard
                            ? Icons.menu_book
                            : Icons.menu_book_outlined,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (showLearningCard)
            Positioned(
              top: 105,
              right: 10,
              width: screenWidth * 0.53,
              child: SafeArea(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        MediaQuery.of(context).size.height * 0.53,
                  ),
                  child: SingleChildScrollView(
                    child: _learningCard(),
                  ),
                ),
              ),
            ),

          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              child: Card(
                color: Colors.black.withValues(alpha: 0.65),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
