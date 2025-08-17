import 'package:flutter/material.dart';
import 'package:task_management_mini_app/screen/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  bool isAdmin = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void login(){
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if(isAdmin){
      if(email == "admin@gmail.com" && password == "admin123"){
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => HomePage(isAdmin: true,),));
      }
      else{
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("invalid admin credentials"))
        );
      }
    }else{
      if(email == "user@gmail.com" && password == "user123"){
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => HomePage(isAdmin: false,),));
      }
      else{
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("invalid user credentials"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(isAdmin ? "Admin Login" : "User Login", style: TextStyle(
                fontSize: 22,fontWeight: FontWeight.bold
              ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {
                    login();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 45),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    )
                  ),
                  child: Text("Login", style: TextStyle(
                    fontSize: 18,
                    color: Colors.white
                  ),
                  )
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(isAdmin ? "Login as User instead?" : "Login as Admin instead?"),
                  TextButton(
                      onPressed: () {
                        setState(() {
                          isAdmin = !isAdmin;
                        });
                      },
                      child: Text(isAdmin ? "Switch to User" :"Switch to Admin",
                      style: const TextStyle(color: Colors.blue),
                      )
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
