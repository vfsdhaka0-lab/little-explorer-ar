
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Little Explorer AR',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF7655D9),
        scaffoldBackgroundColor: const Color(0xFFF8F6FF),
      ),
      home: const HomeScreen(),
    );
  }
}

class LearningCategory {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const LearningCategory({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<LearningCategory> categories = [
    LearningCategory(
      name: 'Alphabet',
      description: 'Learn letters',
      icon: Icons.abc,
      color: Color(0xFFFFD6A5),
    ),
    LearningCategory(
      name: 'Animals',
      description: 'Meet animals',
      icon: Icons.pets,
      color: Color(0xFFCAFFBF),
    ),
    LearningCategory(
      name: 'Numbers',
      description: 'Learn counting',
      icon: Icons.calculate,
      color: Color(0xFFFFADAD),
    ),
    LearningCategory(
      name: 'Human Body',
      description: 'Explore the body',
      icon: Icons.accessibility_new,
      color: Color(0xFFBDB2FF),
    ),
    LearningCategory(
      name: 'Solar System',
      description: 'Explore planets',
      icon: Icons.public,
      color: Color(0xFFA0C4FF),
    ),
    LearningCategory(
      name: 'Science',
      description: 'Discover science',
      icon: Icons.science,
      color: Color(0xFFFFC6FF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FF),
        title: const Text(
          'Little Explorer 🚀',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hello, Little Explorer! 👋',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'What would you like to discover today?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 22),

              Expanded(
                child: GridView.builder(
                  itemCount: categories.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.95,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CategoryScreen(
                              category: category,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: category.color,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category.icon,
                              size: 55,
                              color: const Color(0xFF49377E),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              category.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              category.description,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Explore ✨',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryScreen extends StatelessWidget {
  final LearningCategory category;

  const CategoryScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        backgroundColor: category.color,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                category.icon,
                size: 100,
                color: const Color(0xFF49377E),
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome to ${category.name}!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Get ready to discover and learn '
                'something amazing!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'AR learning will be added in the next milestone!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.view_in_ar),
                label: const Text('Start AR Learning'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
