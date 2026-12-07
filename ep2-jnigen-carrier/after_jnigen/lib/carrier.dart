/// Opérateurs mobiles au Togo.
enum Carrier {
  yas('Yas', 'Mixx by Yas'),
  moov('Moov Africa', 'Flooz'),
  unknown('Opérateur inconnu', null);

  const Carrier(this.label, this.mobileMoney);

  /// Nom affiché de l'opérateur.
  final String label;

  /// Service Mobile Money de l'opérateur, s'il y en a un.
  final String? mobileMoney;
}

/// MCC 615 = Togo ; MNC 01 = Yas (ex-Togocom), 03 = Moov Africa.
Carrier carrierFromMccMnc(String? mccMnc) => switch (mccMnc) {
      '61501' => Carrier.yas,
      '61503' => Carrier.moov,
      _ => Carrier.unknown,
    };
