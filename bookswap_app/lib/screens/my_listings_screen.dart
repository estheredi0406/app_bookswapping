import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/book_provider.dart';
import '../providers/swap_provider.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import '../widgets/swap_card.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'My Listings'),
            Tab(text: 'Sent Offers'),
            Tab(text: 'Received'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyListings(),
          _buildSentOffers(),
          _buildReceivedOffers(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBookDialog(context),
        child: const Icon(Icons.add),
        elevation: 2,
      ),
    );
  }

  Widget _buildMyListings() {
    return Consumer<BookProvider>(
      builder: (context, bookProvider, _) {
        final books = bookProvider.myBooks;

        if (books.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.library_books_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No books listed yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add a book',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return BookCard(
              book: book,
              isOwner: true,
              onEditTap: () => _showEditBookDialog(context, book),
              onDeleteTap: () => _deleteBook(context, book),
            );
          },
        );
      },
    );
  }

  Widget _buildSentOffers() {
    return Consumer<SwapProvider>(
      builder: (context, swapProvider, _) {
        final offers = swapProvider.sentOffers;

        if (offers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.swap_horiz, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No sent offers',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            return SwapCard(
              swap: offers[index],
              isSent: true,
              onCancel: () async {
                await swapProvider.cancelSwapOffer(offers[index]);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Offer cancelled')),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildReceivedOffers() {
    return Consumer<SwapProvider>(
      builder: (context, swapProvider, _) {
        final offers = swapProvider.receivedOffers;

        if (offers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No received offers',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            return SwapCard(
              swap: offers[index],
              isSent: false,
              onAccept: () async {
                final success = await swapProvider.acceptSwapOffer(
                  offers[index],
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Offer accepted!' : 'Failed'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              onReject: () async {
                final success = await swapProvider.rejectSwapOffer(
                  offers[index],
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Offer rejected' : 'Failed'),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Future<void> _showAddBookDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final authorController = TextEditingController();
    BookCondition selectedCondition = BookCondition.good;
    XFile? imageFile;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Add New Book', style: TextStyle(fontSize: 18)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Book Title',
                      prefixIcon: Icon(Icons.book, size: 20),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: authorController,
                    decoration: const InputDecoration(
                      labelText: 'Author',
                      prefixIcon: Icon(Icons.person, size: 20),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BookCondition>(
                    value: selectedCondition,
                    decoration: const InputDecoration(
                      labelText: 'Condition',
                      prefixIcon: Icon(Icons.star, size: 20),
                    ),
                    items: BookCondition.values.map((condition) {
                      return DropdownMenuItem(
                        value: condition,
                        child: Text(condition.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedCondition = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 800,
                        maxHeight: 800,
                        imageQuality: 85,
                      );
                      if (image != null) {
                        setState(() => imageFile = image);
                      }
                    },
                    icon: Icon(
                      imageFile == null ? Icons.image : Icons.check_circle,
                      size: 18,
                    ),
                    label: Text(
                      imageFile == null
                          ? 'Select Cover Image'
                          : 'Image Selected',
                      style: const TextStyle(fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate() && imageFile != null) {
                  Navigator.pop(context);
                  final bookProvider = Provider.of<BookProvider>(
                    context,
                    listen: false,
                  );
                  final success = await bookProvider.createBook(
                    title: titleController.text,
                    author: authorController.text,
                    condition: selectedCondition,
                    imageFile: imageFile!,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success ? 'Book added!' : 'Failed to add book',
                        ),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  }
                } else if (imageFile == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select a cover image'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              },
              child: const Text('Add Book'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditBookDialog(BuildContext context, Book book) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: book.title);
    final authorController = TextEditingController(text: book.author);
    BookCondition selectedCondition = book.condition;
    XFile? newImageFile;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Edit Book', style: TextStyle(fontSize: 18)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Book Title',
                      prefixIcon: Icon(Icons.book, size: 20),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: authorController,
                    decoration: const InputDecoration(
                      labelText: 'Author',
                      prefixIcon: Icon(Icons.person, size: 20),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BookCondition>(
                    value: selectedCondition,
                    decoration: const InputDecoration(
                      labelText: 'Condition',
                      prefixIcon: Icon(Icons.star, size: 20),
                    ),
                    items: BookCondition.values.map((condition) {
                      return DropdownMenuItem(
                        value: condition,
                        child: Text(condition.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedCondition = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 800,
                        maxHeight: 800,
                        imageQuality: 85,
                      );
                      if (image != null) {
                        setState(() => newImageFile = image);
                      }
                    },
                    icon: Icon(
                      newImageFile == null ? Icons.image : Icons.check_circle,
                      size: 18,
                    ),
                    label: Text(
                      newImageFile == null
                          ? 'Change Image'
                          : 'New Image Selected',
                      style: const TextStyle(fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context);
                  final bookProvider = Provider.of<BookProvider>(
                    context,
                    listen: false,
                  );
                  final success = await bookProvider.updateBook(
                    bookId: book.id,
                    title: titleController.text,
                    author: authorController.text,
                    condition: selectedCondition,
                    newImageFile: newImageFile,
                    existingImageUrl: book.imageUrl,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'Book updated!' : 'Failed'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteBook(BuildContext context, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Book?'),
        content: Text(
          'Are you sure you want to delete "${book.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      final success = await bookProvider.deleteBook(book.id, book.imageUrl);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Book deleted' : 'Failed to delete'),
          ),
        );
      }
    }
  }
}
