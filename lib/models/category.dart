import "package:flutter/material.dart";

enum Categories {
  vegetables,
  fruit,
  meat,
  dairy,
  carbs,
  sweets,
  spices,
  convenience,
  hygiene,
  other,
}

//category class, requires two positional arguments, a title and color
class Category {

  const Category(this.title, this.color,);

  final String title;
  final Color color;
}