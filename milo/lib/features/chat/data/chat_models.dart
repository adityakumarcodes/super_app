class ChatUsers {
  ChatUsers({
    required this.name,
    required this.location,
    required this.messageText,
    required this.imageURL,
    required this.time,
    this.phoneNumber,
  });

  String name;
  String location;
  String messageText;
  String imageURL;
  String time;
  String? phoneNumber;
}

class ChatMessage {
  ChatMessage({required this.messageContent, required this.messageType});

  String messageContent;
  String messageType;
}
