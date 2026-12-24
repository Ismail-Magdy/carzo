/// The three company lists in the drawer (Three.pdf). One screen and cubit
/// serve all three; this says which list and how to label it.
enum CompanyType {
  insurance(title: "Insurance Companies", phoneLabel: "Hotline"),
  maintenance(title: "Maintenance Companies", phoneLabel: "Phone Number"),
  rescue(title: "Rescue Companies", phoneLabel: "Phone Number");

  const CompanyType({required this.title, required this.phoneLabel});

  /// App bar title of the list.
  final String title;

  /// Label of the call button on Company Details ("Hotline" for insurance,
  /// "Phone Number" for maintenance, as in the design).
  final String phoneLabel;
}
