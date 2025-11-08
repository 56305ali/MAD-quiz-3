import 'package:flutter/material.dart';

void main() {
  runApp(const FlashcardApp());
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Quiz',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const FlashcardHome(),
    );
  }
}

class Flashcard {
  String question;
  String answer;
  bool learned;
  Flashcard(this.question, this.answer, {this.learned = false});
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<Flashcard> _cards = [
    Flashcard("What is Flutter?", "A UI toolkit by Google."),
    Flashcard("What is Dart?", "A programming language for Flutter."),
    Flashcard("What is Widget?", "Everything in Flutter UI."),
  ];

  Future<void> _refreshCards() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _cards.shuffle();
    });
  }

  void _addNewCard() {
    final newCard = Flashcard("New Question?", "New Answer!");
    _cards.insert(0, newCard);
    _listKey.currentState?.insertItem(0);
  }

  int get learnedCount => _cards.where((c) => c.learned).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshCards,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text("Learned: $learnedCount / ${_cards.length}"),
                background: Container(color: Colors.teal.shade200),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                shrinkWrap: true,
                initialItemCount: _cards.length,
                itemBuilder: (context, index, animation) {
                  final card = _cards[index];
                  return SizeTransition(
                    sizeFactor: animation,
                    child: Dismissible(
                      key: ValueKey(card.question),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) {
                        setState(() {
                          card.learned = true;
                        });
                      },
                      background: Container(
                        color: Colors.green,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.check, color: Colors.white),
                      ),
                      child: FlashcardWidget(card: card),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlashcardWidget extends StatefulWidget {
  final Flashcard card;
  const FlashcardWidget({super.key, required this.card});

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget> {
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 4,
      child: InkWell(
        onTap: () => setState(() => _showAnswer = !_showAnswer),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              _showAnswer ? widget.card.answer : widget.card.question,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _showAnswer ? Colors.teal : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
