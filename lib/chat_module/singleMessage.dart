import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SingleMessage extends StatelessWidget {
  final String? message;
  final bool? isMe;
  final String? image;
  final String? type;
  final String? friendName;
  final String? myName;
  final Timestamp? date;

  const SingleMessage({
    super.key,
    this.message,
    this.isMe,
    this.image,
    this.type,
    this.friendName,
    this.myName,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    DateTime d = DateTime.now();
    if (date != null) {
      d = date!.toDate();
    }
    String time = "${d.hour}:${d.minute.toString().padLeft(2, '0')}";

    return Row(
      mainAxisAlignment: isMe! ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: size.width / 1.4),
          decoration: BoxDecoration(
            color: isMe! ? Colors.purpleAccent : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(15),
              topRight: const Radius.circular(15),
              bottomLeft: isMe! ? const Radius.circular(15) : const Radius.circular(0),
              bottomRight: isMe! ? const Radius.circular(0) : const Radius.circular(15),
            ),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)
            ]
          ),
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Column(
            crossAxisAlignment: isMe! ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // --- TYPE: IMAGE ---
              if (type == 'img')
                GestureDetector(
                  onTap: () {
                    // Optional: Open full screen image code here
                  },
                  child: Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: NetworkImage(message!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                )
              // --- TYPE: LINK (LOCATION) ---
              else if (type == 'link')
                InkWell(
                  onTap: () async {
                    // Extract link logic implies the message contains a URL
                    // Simple regex to find url
                    RegExp exp = RegExp(r'(?:(?:https?|ftp):\/\/)?[\w/\-?=%.]+\.[\w/\-?=%.]+');
                    Iterable<RegExpMatch> matches = exp.allMatches(message!);
                    if (matches.isNotEmpty) {
                       String url = message!.substring(matches.first.start, matches.first.end);
                       if (await canLaunchUrl(Uri.parse(url))) {
                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                       }
                    }
                  },
                  child: Text(
                    message!,
                    style: TextStyle(
                      color: isMe! ? Colors.white : Colors.blue, 
                      decoration: TextDecoration.underline
                    ),
                  ),
                )
              // --- TYPE: TEXT ---
              else
                Text(
                  message!,
                  style: TextStyle(
                    fontSize: 16, 
                    color: isMe! ? Colors.white : Colors.black87
                  ),
                ),

              const SizedBox(height: 5),
              Text(
                time,
                style: TextStyle(fontSize: 10, color: isMe! ? Colors.white70 : Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}