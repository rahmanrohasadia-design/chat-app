import 'package:chat_app_flutter/components/chat_bubble.dart';
import 'package:chat_app_flutter/components/my_textfield.dart';
import 'package:chat_app_flutter/services/auth/auth_service.dart';
import 'package:chat_app_flutter/services/chat/chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

   const ChatPage({
    super.key,
    required this.receiverEmail,
    required this.receiverID,
    });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
    // text controller
    final TextEditingController _messageController = TextEditingController();

    // chat & auth services 
    final ChatService _chatService = ChatService();
    final AuthService _authService = AuthService();
    
    // for textfield focus
    FocusNode myFocusNode = FocusNode();

    @override
    void initState (){
      super.initState();

      // add listener focus node
      myFocusNode.addListener((){
        if (myFocusNode.hasFocus){

          Future.delayed(
            const Duration(milliseconds: 500),
            () => scrollDown(),
           );
        }
      });
      //wait a bit 
      Future.delayed(const Duration(microseconds: 500), 
      () => scrollDown(),
      );
    }

    @override
    void dispose (){
      myFocusNode.dispose();
      _messageController.dispose();
      super.dispose();
    }

    // scroll controller 
    final ScrollController _scrollController = ScrollController();
    void scrollDown(){
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent, 
        duration: const Duration(seconds: 1), 
        curve: Curves.fastOutSlowIn,
        );
      
    }

    // send msg 
    void sendMessage() async{
      //if something inside textfield
      if(_messageController.text.isNotEmpty){
        // send the msg 
        await _chatService.sendMessage(widget.receiverID, _messageController.text);

        // clear text 
        _messageController.clear();
      }
      scrollDown();
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor : Theme.of(context).colorScheme.surface,
       appBar: AppBar(
        centerTitle: true,
        title: Text(widget.receiverEmail),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        elevation: 0,
      ),
      body: Column(
        children: [
         // display all msg 
         Expanded(
          child: _buildMessageList(),
          ), 

          // user input
          _buildUserInput(),

        ],
      ),
    );
  }

  // msg list 
  Widget _buildMessageList(){
    String sendrID = _authService.getCurrentUser()!.uid;
    return StreamBuilder(
      stream: _chatService.getMessage(widget.receiverID, sendrID), 
      builder: (context , shapshot){
        // error 
        if (shapshot.hasError){
          return const Text('Error');
        }
        // loading
        if(shapshot.connectionState==ConnectionState.waiting){
          return const Text('Loading..');
        }
        // return list view
        return ListView(
          controller: _scrollController,
          children: 
          shapshot.data!.docs.map((doc) => _buildMessageItem(doc)).toList(),
        );  
      }
    );
  }

  // msg item
  Widget _buildMessageItem(DocumentSnapshot doc){
    Map<String, dynamic> data = doc.data() as Map <String, dynamic>;

    // is current user
    bool isCurrentUser = data['senderID']== _authService.getCurrentUser()!.uid;

    // align msg to the right if sendr current user, otherwise left
    var alignment = 
        isCurrentUser ? Alignment.centerRight : Alignment.centerLeft;
    return Container(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: 
        isCurrentUser ? CrossAxisAlignment.end: CrossAxisAlignment.start,  
      children:[ 
        ChatBubble(
          message: data['message'], 
          isCurrentUser: isCurrentUser
          ) 
      ]
    ),
  );
}

  // msg input
  Widget _buildUserInput(){
    return Padding(
      padding: const EdgeInsets.only(bottom: 50.0),
      child: Row(
        children: [
          Expanded(
            child: MyTextfield(
              controller: _messageController,
              hintText: 'Type a message',
              obscureText: false,
              focusNode: myFocusNode,
              ),
             ),
             //send button
             Container(
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle
                ),
                margin:   EdgeInsets.only(right: 25),
               child: IconButton(
                onPressed: sendMessage, 
                icon: const Icon(
                  Icons.arrow_upward, 
                  color: Colors.white,),
                ),
             )
        ],
      ),
    );
  } 
}