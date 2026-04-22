// convert string to double
double convertStringToDouble(String string) {
  double? result = double.tryParse(string);
  return result ?? 0;
}

// calculate months since first expense
int calculateMonthCount(int startYear, int startMonth,
    int currentYear, int currentMonth) {
  int monthCount =
      (currentYear - startYear) * 12 + currentMonth - startMonth + 1;
  return monthCount;
}

// get month name from month number
String getMonthName(int month) {
  List<String> months = [
    'J', 'F', 'M', 'A', 'M', 'J',
    'J', 'A', 'S', 'O', 'N', 'D'
  ];
  return months[month - 1];
}