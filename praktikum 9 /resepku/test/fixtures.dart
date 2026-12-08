import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const String recipesJson = '''
{
  "recipes": [
    {
      "id": 1,
      "name": "Classic Margherita Pizza",
      "ingredients": [
        "Pizza dough",
        "Tomato sauce",
        "Fresh mozzarella cheese",
        "Fresh basil leaves",
        "Olive oil",
        "Salt and pepper to taste"
      ],
      "instructions": [
        "Preheat the oven to 475°F (245°C).",
        "Roll out the pizza dough and spread tomato sauce evenly.",
        "Top with slices of fresh mozzarella and fresh basil leaves.",
        "Drizzle with olive oil and season with salt and pepper.",
        "Bake in the preheated oven for 12-15 minutes or until the crust is golden brown.",
        "Slice and serve hot."
      ],
      "prepTimeMinutes": 20,
      "cookTimeMinutes": 15,
      "servings": 4,
      "difficulty": "Easy",
      "cuisine": "Italian",
      "caloriesPerServing": 300,
      "tags": ["Pizza", "Italian"],
      "userId": 166,
      "image": "https://cdn.dummyjson.com/recipe-images/1.webp",
      "rating": 4.6,
      "reviewCount": 98,
      "mealType": ["Dinner"]
    },
    {
      "id": 2,
      "name": "Vegetarian Stir-Fry",
      "ingredients": [
        "Broccoli florets",
        "Sliced carrots",
        "Sliced bell peppers",
        "Soy sauce",
        "Ginger",
        "Garlic",
        "Sesame oil"
      ],
      "instructions": [
        "Heat sesame oil in a wok over medium-high heat.",
        "Add ginger and garlic, stir for 30 seconds.",
        "Add the vegetables and stir-fry for 5 minutes.",
        "Pour in the soy sauce and cook for 2 more minutes.",
        "Serve hot with steamed rice."
      ],
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 20,
      "servings": 3,
      "difficulty": "Medium",
      "cuisine": "Asian",
      "caloriesPerServing": 250,
      "tags": ["Vegetarian", "Stir-fry"],
      "userId": 97,
      "image": "https://cdn.dummyjson.com/recipe-images/2.webp",
      "rating": 4.7,
      "reviewCount": 26,
      "mealType": ["Lunch"]
    },
    {
      "id": 3,
      "name": "Chicken Alfredo Pasta",
      "ingredients": [
        "Fettuccine pasta",
        "Chicken breast",
        "Heavy cream",
        "Parmesan cheese",
        "Garlic",
        "Butter"
      ],
      "instructions": [
        "Cook the fettuccine according to the package instructions.",
        "Season the chicken and cook in butter until golden.",
        "Add garlic and cream, simmer for 5 minutes.",
        "Stir in the parmesan until the sauce thickens.",
        "Toss the pasta in the sauce and serve hot."
      ],
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 20,
      "servings": 4,
      "difficulty": "Medium",
      "cuisine": "Italian",
      "caloriesPerServing": 500,
      "tags": ["Pasta", "Chicken"],
      "userId": 120,
      "image": "https://cdn.dummyjson.com/recipe-images/3.webp",
      "rating": 4.9,
      "reviewCount": 67,
      "mealType": ["Dinner"]
    }
  ],
  "total": 50,
  "skip": 0,
  "limit": 3
}
''';

http.Client okClient() {
  return MockClient((request) async => http.Response(recipesJson, 200));
}

void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
