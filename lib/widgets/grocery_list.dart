import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/widgets/new_item.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  //create an empty list of grocery items
  List<GroceryItem> _groceryItems = [];

  //variable used to store loading boolean
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  //functions for loading shopping items from the database
  void _loadItems() async {
    //variable used to store the url of the database
    final url = Uri.https(
      'learn-c6f8e-default-rtdb.firebaseio.com',
      'shopping-list.json',
    );

    //
    try {
      //telling the database we want to get what is stored inside it and assigning it to a response variable
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later.';
        });
      }

      //if there is nothing stored in the database stop the loading activity
      if (response.body == 'null') {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      //turning the json data stored in the response variable back into a map and assigning it to the
      // listdata variable
      final Map<String, dynamic> listData = json.decode(response.body);

      //creating an empty list of groceryitems
      final List<GroceryItem> loadedItems = [];

      //for every item in the listdata map (.entries converts it to an iterable)
      for (final item in listData.entries) {
        //created a variable that stores the raw category string
        final category = categories.entries
        //categories.entries, checks the map of categories
            .firstWhere(
          //first where compares the value from the database to the title values of the categories
          //amd stops when it finds a match
              (catItem) => catItem.value.title == item.value['category'],
          //extracts the category object so it can be used by calling the category variable
            ).value;


        //add the item into the empty loaded items list
        loadedItems.add(
          GroceryItem(
            id: item.key,
            name: item.value['name'],
            quantity: item.value['quantity'],
            category: category,
          ),
        );
      }
      //change the loading boolean's value to false, and update the grocery items list
      setState(() {
        _groceryItems = loadedItems;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Something went wrong! Please try again later.';
      });
    }
  }

  //function used to add new gorcery items to the d
  void _addItem() async {
    final newItem = await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => const NewItem()));

    if (newItem == null) {
      return;
    }

    setState(() {
      _groceryItems.add(newItem);
    });
  }

  void _removeItem(GroceryItem item) async {
    //stores the index of the item being deleted in a variable
    final index = _groceryItems.indexOf(item);

    //removes the item from the UI
    setState(() {
      _groceryItems.remove(item);
    });

    //gets the specific id of the element in question and uses that as a pointer for deletion
    final url = Uri.https(
      'learn-c6f8e-default-rtdb.firebaseio.com',
      'shopping-list/${item.id}.json',
    );

    //removes the item from the database
    final response = await http.delete(url);

    //if there is some error of some kind, insert the item back into it's original place
    if (response.statusCode >= 400) {
      // Optional: Show error message
      setState(() {
        _groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //creates a variable that is used to control what is displayed on the screen
    Widget content = const Center(child: Text('No items added yet.'));

    //if isLoading is true, display a loading circle
    if (_isLoading) {
      content = const Center(child: CircularProgressIndicator());
    }

    //if the groceryitems list is populated, display a listview
    if (_groceryItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (ctx, index) => Dismissible(
          onDismissed: (direction) {
            _removeItem(_groceryItems[index]);
          },
          key: ValueKey(_groceryItems[index].id),
          child: ListTile(
            title: Text(_groceryItems[index].name),
            leading: Container(
              width: 24,
              height: 24,
              color: _groceryItems[index].category.color,
            ),
            trailing: Text(_groceryItems[index].quantity.toString()),
          ),
        ),
      );
    }

    //display the error if there is one
    if (_error != null) {
      content = Center(child: Text(_error!));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Groceries'),
        actions: [IconButton(onPressed: _addItem, icon: const Icon(Icons.add))],
      ),
      body: content,
    );
  }
}
