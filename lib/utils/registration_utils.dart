/// Decides which My Events tab a registration belongs to.
///
/// [eventDate] is the date of the event itself, not the date on which the
/// student registered. It is null when the event is no longer published.
/// An event stays upcoming until the end of its day, because the start time
/// is stored separately as text.
bool isUpcomingRegistration({
  required String status,
  required DateTime? eventDate,
  required DateTime now,
}) {
  if (status == 'attended' || eventDate == null) return false;

  final today = DateTime(now.year, now.month, now.day);
  return !eventDate.isBefore(today);
}
