enum UpdateStatus {
  updated('更新あり'),
  noUpdate('更新なし'),
  unknown('未確認'),
  unsupported('未対応');

  final String label;
  const UpdateStatus(this.label);
}
