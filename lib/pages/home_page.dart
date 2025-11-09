import 'package:chat_app_flutter/components/my_drawer.dart';
import 'package:chat_app_flutter/components/user_tile.dart';
import 'package:chat_app_flutter/pages/chat_page.dart';
import 'package:chat_app_flutter/services/auth/auth_service.dart';
import 'package:chat_app_flutter/services/chat/chat_service.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
   HomePage({super.key}); 
  
  //chat and auth services
  final ChatService _chatService = ChatService();  
  final AuthService _authService = AuthService(); 


  @override 
  Widget build(BuildContext context) { 
    return Scaffold(
       backgroundColor : Theme.of(context).colorScheme.background,
      appBar: AppBar(
        centerTitle: true,
        title:const Text("Home"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        elevation: 0,
      ),

      drawer:const MyDrawer(), 
      body: _buildUserList(),
    );
  }
  // build a list of users for the current log in user
  Widget _buildUserList(){
    return StreamBuilder(
      stream: _chatService.getUserStream(),
     builder: (context,snapshot){
      // error 
      if (snapshot.hasError){
        return const Text("Error");
      }
      // loading..
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Text("Loading..");
      }
      // return list view 
      return ListView(
        children: snapshot.data!.map<Widget>
        ((UserData) => _buildUserListItem(UserData,context))
        .toList(),

        );
       }
     );
  }
  //build individual list tile for user
  Widget _buildUserListItem(
    Map<String, dynamic>userData,BuildContext context){
    //display all user except current user 
    if(userData['email']!= _authService.getCurrentUser()!.email){
      return UserTile(
      text: userData['email'],
      onTap: (){
        // tapeed on a  user ->  go to chat  
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context)=> ChatPage(
              receiverEmail: userData['email'],
              receiverID: userData['uid'],
            ),
           ),
        );
      },
     );
    }
     else{
      return Container();
     }
    }
  }