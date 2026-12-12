enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  read('Read');

  const ReadingStatus(this.label);

  final String label;

  static ReadingStatus fromName(String name) {
    for (final status in values) {
      if (status.name == name) return status;
    }
    throw const FormatException('status');
  }
}
