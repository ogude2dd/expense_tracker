import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../bar_graph/bar_graph.dart';
import '../components/my_button.dart';
import '../components/my_text_field.dart';
import '../database/expense_database.dart';
import '../helper/helper_functions.dart';
import '../models/expense.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  Future<Map<String, double>>? _monthlyTotalsFuture;
  Future<double>? _currentMonthTotalFuture;

  @override
  void initState() {
    Provider.of<ExpenseDatabase>(context, listen: false).readExpenses();
    refreshData();
    super.initState();
  }

  void refreshData() {
    _monthlyTotalsFuture =
        Provider.of<ExpenseDatabase>(context, listen: false)
            .calculateMonthlyTotals();
    _currentMonthTotalFuture =
        Provider.of<ExpenseDatabase>(context, listen: false)
            .calculateCurrentMonthTotal();
  }

  // open add expense dialog
  void openNewExpenseBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyTextField(
              hintText: 'Name',
              controller: nameController,
            ),
            const SizedBox(height: 8),
            MyTextField(
              hintText: 'Amount',
              controller: amountController,
            ),
          ],
        ),
        actions: [
          MyButton(
            text: 'Save',
            onTap: () async {
              if (nameController.text.isNotEmpty &&
                  amountController.text.isNotEmpty) {
                Navigator.pop(context);

                Expense newExpense = Expense()
                  ..name = nameController.text
                  ..amount =
                  convertStringToDouble(amountController.text)
                  ..date = DateTime.now();

                await Provider.of<ExpenseDatabase>(context,
                    listen: false)
                    .createNewExpense(newExpense);

                refreshData();
                nameController.clear();
                amountController.clear();
              }
            },
          ),
        ],
      ),
    );
  }

  // open edit expense dialog
  void openEditBox(Expense expense) {
    String existingName = expense.name;
    String existingAmount = expense.amount.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyTextField(
              hintText: existingName,
              controller: nameController,
            ),
            const SizedBox(height: 8),
            MyTextField(
              hintText: existingAmount,
              controller: amountController,
            ),
          ],
        ),
        actions: [
          MyButton(
            text: 'Save',
            onTap: () async {
              if (nameController.text.isNotEmpty ||
                  amountController.text.isNotEmpty) {
                Navigator.pop(context);

                Expense updatedExpense = Expense()
                  ..name = nameController.text.isNotEmpty
                      ? nameController.text
                      : existingName
                  ..amount = amountController.text.isNotEmpty
                      ? convertStringToDouble(amountController.text)
                      : expense.amount
                  ..date = expense.date;

                await Provider.of<ExpenseDatabase>(context,
                    listen: false)
                    .updateExpense(expense.id, updatedExpense);

                refreshData();
                nameController.clear();
                amountController.clear();
              }
            },
          ),
        ],
      ),
    );
  }

  // open delete expense dialog
  void openDeleteBox(Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense?'),
        actions: [
          MyButton(
            text: 'Delete',
            onTap: () async {
              Navigator.pop(context);
              await Provider.of<ExpenseDatabase>(context,
                  listen: false)
                  .deleteExpense(expense.id);
              refreshData();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseDatabase>(
      builder: (context, value, child) {
        int startMonth = value.getStartMonth();
        int startYear = value.getStartYear();
        int currentMonth = DateTime.now().month;
        int currentYear = DateTime.now().year;

        int monthCount = calculateMonthCount(
            startYear, startMonth, currentYear, currentMonth);

        List<double> monthlySummary = List.generate(monthCount, (index) {
          int year = startYear + (startMonth + index - 1) ~/ 12;
          int month = (startMonth + index - 1) % 12 + 1;
          double total = 0.0;

          for (var expense in value.allExpenses) {
            if (expense.date.month == month &&
                expense.date.year == year) {
              total += expense.amount;
            }
          }
          return total;
        });

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          floatingActionButton: FloatingActionButton(
            onPressed: openNewExpenseBox,
            backgroundColor: Colors.black,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: FutureBuilder<double>(
              future: _currentMonthTotalFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${snapshot.data!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(DateTime.now()),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  );
                }
                return const Text('Loading...');
              },
            ),
          ),
          body: Column(
            children: [
              // bar graph
              SizedBox(
                height: 250,
                child: MyBarGraph(
                  monthlySummary: monthlySummary,
                  startMonth: startMonth,
                ),
              ),

              const SizedBox(height: 25),

              // expense list
              Expanded(
                child: ListView.builder(
                  itemCount: value.allExpenses.length,
                  itemBuilder: (context, index) {
                    int reversedIndex =
                        value.allExpenses.length - 1 - index;
                    Expense individualExpense =
                    value.allExpenses[reversedIndex];

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 25),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                individualExpense.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                DateFormat('dd MMM yyyy')
                                    .format(individualExpense.date),
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                '\$${individualExpense.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () =>
                                    openEditBox(individualExpense),
                                child: const Icon(Icons.edit,
                                    size: 20, color: Colors.grey),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    openDeleteBox(individualExpense),
                                child: const Icon(Icons.delete,
                                    size: 20, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}