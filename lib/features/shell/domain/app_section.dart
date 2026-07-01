enum AppSection {
  pos(labelKey: 'section.pos.label', subtitleKey: 'section.pos.subtitle'),
  warehouse(
    labelKey: 'section.warehouse.label',
    subtitleKey: 'section.warehouse.subtitle',
  );

  const AppSection({required this.labelKey, required this.subtitleKey});

  final String labelKey;
  final String subtitleKey;
}
