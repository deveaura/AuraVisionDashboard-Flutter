enum UserRole {
  superAdmin(id: 1, name: "SuperAdmin"),
  admin(id: 2, name: "Admin"),
  security(id: 3, name: "SecurityAgent");

  final int id;
  final String name;

  const UserRole({required this.id, required this.name});
}
