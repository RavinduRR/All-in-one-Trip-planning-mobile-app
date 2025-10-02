import 'package:allinone/AITravelPlan/Review.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

class SelectBudget extends StatefulWidget {
  final List<String> places; // Changed to accept list of places
  final String travelerType;
  final DateTime startDate;
  final DateTime endDate;

  const SelectBudget({
    required this.places,
    required this.travelerType,
    required this.startDate,
    required this.endDate,
    super.key,
  });

  @override
  _SelectBudgetState createState() => _SelectBudgetState();
}

class _SelectBudgetState extends State<SelectBudget> {
  String? selectedBudget;
  final List<Map<String, dynamic>> budgetOptions = [
    {
      'type': 'cheap',
      'title': 'Budget',
      'description': 'Economical options for savings',
      'color': Colors.green,
      'icon': Icons.attach_money,
    },
    {
      'type': 'moderate',
      'title': 'Moderate',
      'description': 'Comfortable experience',
      'color': Colors.blue,
      'icon': Icons.money,
    },
    {
      'type': 'luxury',
      'title': 'Luxury',
      'description': 'Premium experience',
      'color': Colors.purple,
      'icon': Icons.diamond,
    },
  ];

  String getTravelerText(String type) {
    switch (type) {
      case 'single':
        return 'Just Me';
      case 'couple':
        return 'A Couple';
      case 'family':
        return 'Family';
      case 'friends':
        return 'Friends';
      default:
        return type;
    }
  }

  String getBudgetText(String type) {
    switch (type) {
      case 'cheap':
        return 'Budget';
      case 'moderate':
        return 'Moderate';
      case 'luxury':
        return 'Luxury';
      default:
        return type;
    }
  }

  int getDuration() {
    return widget.endDate.difference(widget.startDate).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final duration = getDuration();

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
          // Budget Selection Title
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Budget',
                  style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Choose spending habits for your trip',
                  style: TextStyle(color: Colors.grey, fontSize: 20),
                ),
              ],
            ),
          ),

          // Budget Options
          Expanded(
            child: ListView.builder(
              itemCount: budgetOptions.length,
              itemBuilder: (context, index) {
                final option = budgetOptions[index];
                final isSelected = selectedBudget == option['type'];

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Card(
                    elevation: isSelected ? 4 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isSelected
                          ? BorderSide(color: option['color'], width: 2)
                          : BorderSide(color: Colors.grey.shade300),
                    ),
                    child: ListTile(
                      leading: Icon(
                        option['icon'],
                        color: isSelected
                            ? option['color']
                            : option['color'].withOpacity(0.7),
                        size: 32,
                      ),
                      title: Text(
                        option['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? option['color'] : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        option['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected ? option['color'] : Colors.grey,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          selectedBudget = option['type'];
                        });
                      },
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                );
              },
            ),
          ),

          // Continue button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: selectedBudget == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Review(
                            places: widget.places, // Pass the list of places
                            travelerType: widget.travelerType,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            budgetType: selectedBudget!,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text('Continue', style: TextStyle(fontSize: 18)),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
