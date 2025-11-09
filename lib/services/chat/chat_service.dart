import 'package:chat_app_flutter/models/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  // get instance of firestore & auth
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // get user stream
  Stream<List<Map<String, dynamic>>> getUserStream(){
    return _firestore.collection('Users').snapshots().map((snapshot){
      return snapshot.docs.map((doc){
        // go through each individual user
        final user = doc.data();

        //return user
        return user;
      }).toList();
    });
  }

  //send masssge
  Future<void>sendMessage(String receiverID, message)async{
    // get current user info 
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail =_auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now(); 

    // create a new message  
    Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverID,
      message: message,
      timestamp: timestamp.toString(),
      ) ;
    // construct chat room  ID for the two users (store  uniqueness)
    List<String> ids = [currentUserID,receiverID];
    ids.sort();
    String chatRoomID = ids.join('_');

    // add new message  to database
    await _firestore
       .collection("chat_rooms")
       .doc (chatRoomID)
       .collection("message")
       .add(newMessage.toMap());
  }
  //get massages 
  Stream<QuerySnapshot> getMessage (String userID , otherUserID){
    // chat room ID 2user
    List<String> ids = [userID,otherUserID];
    ids.sort();
    String chatRoomID = ids.join('_');

    return _firestore
    .collection("chat_rooms")
    .doc(chatRoomID)
    .collection("message")
    .orderBy("timestamp",descending: false)
    .snapshots();
  }
  


}