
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
      'habitat': 'African grasslands and savannas',
      'food': 'Meat. Lions hunt animals such as zebras.',
      'fact':
          'A lion is called the king of the jungle, but it usually lives in grasslands.',
    },
    'elephant': {
      'emoji': '🐘',
      'habitat': 'African and Asian forests and grasslands',
      'food': 'Grass, leaves, bark and fruit.',
      'fact':
          'An elephant uses its long trunk to smell, drink and pick up food.',
    },
    'tiger': {
      'emoji': '🐅',
      'habitat': 'Forests, grasslands and wetlands in Asia',
      'food': 'Meat. Tigers hunt animals such as deer and wild pigs.',
      'fact':
          'Every tiger has a unique pattern of stripes.',
    },
    'giraffe': {
      'emoji': '🦒',
      'habitat': 'African savannas and open woodlands',
      'food': 'Leaves, especially from acacia trees.',
      'fact':
          'A giraffe is the tallest living land animal.',
    },
    'dinosaur': {
      'emoji': '🦖',
      'habitat':
          'Dinosaurs lived in many habitats around the world.',
      'food':
          'It depends on the dinosaur. Some ate plants and others ate meat.',
      'fact':
          'Most dinosaurs lived millions of years ago. Birds are living descendants of theropod dinosaurs.',
    },
  };

  Future<String> _copyModel(String animal) async {
    final directory = await getApplicationDocumentsDirectory();
    final modelFile = File('${directory.path}/$animal.glb');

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

    return Card(
      elevation: 8,
      color: Colors.white.withValues(alpha: 0.96),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  info['emoji']!,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    animals[selectedAnimal]!,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Hide learning card',
                  onPressed: () {
                    setState(() {
                      showLearningCard = false;
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            _cardInfo(
              Icons.public,
              'Habitat',
              info['habitat']!,
            ),
            _cardInfo(
              Icons.restaurant,
              'Food',
              info['food']!,
            ),
            _cardInfo(
              Icons.lightbulb,
              'Fun fact',
              info['fact']!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardInfo(
    IconData icon,
    String heading,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.green.shade700,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  height: 1.3,
                ),
                children: [
                  TextSpan(
                    text: '$heading: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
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
      showPlanes: true,
      showWorldOrigin: false,
      handleTaps: true,
    );

    objectManager.onInitialize();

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

      final modelScale = selectedAnimal == 'giraffe'
          ? 0.15
          : 0.2;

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
          0.0,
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
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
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
                    const SizedBox(width: 8),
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
              left: 12,
              right: 12,
              bottom: 90,
              child: SafeArea(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        MediaQuery.of(context).size.height * 0.38,
                  ),
                  child: SingleChildScrollView(
                    child: _learningCard(),
                  ),
                ),
              ),
            ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
