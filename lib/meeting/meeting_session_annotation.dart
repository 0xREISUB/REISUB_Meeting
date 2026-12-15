part of 'meeting_session.dart';

/// Drawing on the shared screen. Drawings travel on LiveKit's data channel,
/// not in the video: every device draws them over the shared picture itself.
extension MeetingSessionAnnotation on MeetingSession {
  void _sendAnnotation(Map<String, Object?> message, {List<String>? to}) {
    final local = room.localParticipant;
    if (local == null || !connection.isConnected) return;
    unawaited(
      local
          .publishData(
            encodeAnnotation(message),
            reliable: true,
            topic: annotationTopic,
            destinationIdentities: to,
          )
          .catchError((Object error) {
            developer.log('Could not send a drawing: $error');
          }),
    );
  }

  void _onAnnotationData(DataReceivedEvent event) {
    if (event.topic != annotationTopic || _inactive) return;
    final sender = event.participant?.identity ?? event.participantIdentity;
    if (sender.isEmpty) return;
    annotations.receive(sender, event.data);
  }

  /// The server's screen-share slot says who shares; before it has been
  /// read, whoever publishes a screen does.
  void _updateAnnotationSharer() {
    final held = sharing?.state.screenShareIdentity ?? '';
    final local = room.localParticipant;
    String? sharer = held.isNotEmpty ? held : null;
    if (sharer == null && local != null && isSharingScreen) {
      sharer = local.identity;
    }
    sharer ??= room.remoteParticipants.values
        .where(_hasScreenShare)
        .firstOrNull
        ?.identity;
    // The slot is kept a moment after a share stops; no picture, no board.
    final someoneShares =
        isSharingScreen || room.remoteParticipants.values.any(_hasScreenShare);
    annotations.setSharer(someoneShares ? sharer : null);
  }
}
