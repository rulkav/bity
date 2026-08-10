class UpgradeModule {
  const UpgradeModule({
    required this.id,
    required this.branchId,
    required this.title,
    required this.description,
    required this.cost,
    this.prerequisites = const <String>[],
  });

  static const UpgradeModule basicQuantitySensor = UpgradeModule(
    id: 'basic_quantity_sensor',
    branchId: 'recognition_sensors',
    title: 'Basic Quantity Sensor',
    description: 'Reveals useful quantity groups without giving the answer.',
    cost: 20,
  );

  final String id;
  final String branchId;
  final String title;
  final String description;
  final int cost;
  final List<String> prerequisites;

  bool prerequisitesMet(Set<String> installedModuleIds) =>
      prerequisites.every(installedModuleIds.contains);
}

class ModuleInventory {
  ModuleInventory({Set<String>? purchased, Set<String>? installed})
    : purchased = purchased ?? <String>{},
      installed = installed ?? <String>{};

  final Set<String> purchased;
  final Set<String> installed;

  bool purchase(UpgradeModule module, Set<String> installedModuleIds) {
    if (!module.prerequisitesMet(installedModuleIds)) {
      return false;
    }
    purchased.add(module.id);
    return true;
  }

  bool install(UpgradeModule module) {
    if (!purchased.contains(module.id)) {
      return false;
    }
    installed.add(module.id);
    return true;
  }
}
