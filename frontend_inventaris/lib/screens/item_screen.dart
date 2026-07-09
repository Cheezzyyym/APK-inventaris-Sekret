import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Import BLoC Item
import '../blocs/item/item_bloc.dart';
import '../blocs/item/item_event.dart';
import '../blocs/item/item_state.dart';

// Import BLoC Category
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ItemBloc>().add(FetchItems());
  }

  void _showItemDialog(BuildContext context, {int? id, int? currentCategoryId, String? currentName, int? currentStock}) {
    final nameController = TextEditingController(text: currentName);
    final stockController = TextEditingController(text: currentStock?.toString());
    int? selectedCategoryId = currentCategoryId;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(id == null ? 'Tambah Barang' : 'Edit Barang', style: const TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlocBuilder<CategoryBloc, CategoryState>(
                      builder: (context, state) {
                        if (state is CategoryLoaded) {
                          return DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: 'Pilih Kategori',
                              filled: true,
                              fillColor: Colors.grey[100],
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            initialValue: selectedCategoryId,
                            items: state.categories.map((category) {
                              return DropdownMenuItem<int>(value: category.id, child: Text(category.name));
                            }).toList(),
                            onChanged: (value) => setState(() => selectedCategoryId = value),
                          );
                        }
                        return const CircularProgressIndicator();
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Barang',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Stok Barang',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  onPressed: () {
                    if (nameController.text.isNotEmpty && stockController.text.isNotEmpty && selectedCategoryId != null) {
                      final stock = int.tryParse(stockController.text) ?? 0;
                      if (id == null) {
                        context.read<ItemBloc>().add(AddItem(selectedCategoryId!, nameController.text, stock));
                      } else {
                        context.read<ItemBloc>().add(UpdateItem(id, selectedCategoryId!, nameController.text, stock));
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Data Barang', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: BlocBuilder<ItemBloc, ItemState>(
        builder: (context, state) {
          if (state is ItemLoading) return const Center(child: CircularProgressIndicator());
          if (state is ItemError) return Center(child: Text(state.message));
          if (state is ItemLoaded) {
            if (state.items.isEmpty) return const Center(child: Text('Belum ada barang.', style: TextStyle(color: Colors.grey)));
            
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                final item = state.items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05), 
                        blurRadius: 10, 
                        offset: const Offset(0, 4)
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1), 
                        borderRadius: BorderRadius.circular(12)
                      ),
                      child: const Icon(Icons.inventory_2, color: Colors.green),
                    ),
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(6)),
                            child: Text(item.categoryName ?? 'Tanpa Kategori', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: item.stock > 5 ? Colors.green[100] : Colors.red[100], 
                              borderRadius: BorderRadius.circular(6)
                            ),
                            child: Text('Stok: ${item.stock}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: item.stock > 5 ? Colors.green[800] : Colors.red[800])),
                          ),
                        ],
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.orange),
                          onPressed: () => _showItemDialog(context, id: item.id, currentCategoryId: item.categoryId, currentName: item.name, currentStock: item.stock),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => context.read<ItemBloc>().add(DeleteItem(item.id)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemDialog(context),
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Barang', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}