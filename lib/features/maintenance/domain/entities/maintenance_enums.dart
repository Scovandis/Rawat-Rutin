enum TriggerType {
  time,
  usage;

  String get label => switch (this) {
        TriggerType.time => 'Berdasarkan Waktu',
        TriggerType.usage => 'Berdasarkan Penggunaan / Angka',
      };
}

enum MaintenanceScope {
  personal,
  household;

  String get label => switch (this) {
        MaintenanceScope.personal => 'Pribadi',
        MaintenanceScope.household => 'Rumah',
      };
}

enum MaintenanceCategory {
  vehicle,
  homeElectronics,
  hobby,
  personalHealth;

  String get label => switch (this) {
        MaintenanceCategory.vehicle => 'Kendaraan',
        MaintenanceCategory.homeElectronics => 'Elektronik Rumah',
        MaintenanceCategory.hobby => 'Hobi',
        MaintenanceCategory.personalHealth => 'Kesehatan Personal',
      };
}

enum HealthLevel { critical, soon, safe }
