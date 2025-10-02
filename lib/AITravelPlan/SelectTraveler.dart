import 'package:allinone/AITravelPlan/SelectDate.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

class SelectTraveler extends StatefulWidget {
  final List<String> places; // Changed to accept list of places

  const SelectTraveler({required this.places, super.key});

  @override
  _SelectTravelerState createState() => _SelectTravelerState();
}

class _SelectTravelerState extends State<SelectTraveler> {
  String? selectedOption;

  final List<Map<String, dynamic>> options = [
    {
      'title': 'Just Me',
      'description': 'A Solo travels in exploration',
      'icon': Icons.person,
      'value': 'single',
      'color': Colors.blue,
    },
    {
      'title': 'A Couple',
      'description': 'Two travels in tandem',
      'icon': Icons.people_outline,
      'value': 'couple',
      'color': Colors.red,
    },
    {
      'title': 'Family',
      'description': 'A group of fun loving adventurers',
      'icon': Icons.family_restroom,
      'value': 'family',
      'color': Colors.green,
    },
    {
      'title': 'Friends',
      'description': 'A bunch of thrill-seekers',
      'icon': Icons.group,
      'value': 'friends',
      'color': Colors.yellow,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(''),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 0.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Who is Traveling?',
                  style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Choose your travel style',
                  style: TextStyle(fontSize: 20, color: Colors.grey),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedOption == option['value'];

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Card(
                    elevation: isSelected ? 1 : 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isSelected
                          ? BorderSide(color: AppColors.primaryColor, width: 2)
                          : BorderSide(color: Colors.grey.shade300, width: 1),
                    ),
                    child: ListTile(
                      leading: Icon(
                        option['icon'],
                        size: 32,
                        color: isSelected
                            ? AppColors.primaryColor
                            : option['color'],
                      ),
                      title: Text(
                        option['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        option['description'],
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.grey,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          selectedOption = option['value'];
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: selectedOption == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SelectDate(
                            places: widget.places, // Pass the list of places
                            travelerType: selectedOption!,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: AppColors.primaryColor,
              ),
              child: Text(
                'Continue',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }
}
