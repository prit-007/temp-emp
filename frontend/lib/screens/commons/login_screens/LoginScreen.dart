import "package:emp_manage_system/screens/admin/admin_dashboard/admin_dashboard_page.dart";
import "package:emp_manage_system/screens/commons/login_screens/OurLoginScreen.dart";
import "package:flutter/material.dart";

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    var screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SizedBox(
        width: screenWidth,
        height: screenHeight,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Image(
                  image: NetworkImage(
                      "https://imgs.search.brave.com/QGADtgig-lVsktNO63mybzHUA6SrxJGWyjQ05Frsj3k/rs:fit:500:0:0:0/g:ce/aHR0cHM6Ly9keW5h/bWljLmJyYW5kY3Jv/d2QuY29tL2Fzc2V0/L2xvZ28vMjYwNWM5/MGUtOWQ1MS00ZjEx/LTk1OWQtZDU2MTk1/ZWE1NmJhL2xvZ28t/c2VhcmNoLWdyaWQt/MXg_bG9nb1RlbXBs/YXRlVmVyc2lvbj0x/JnY9NjM4MjgyMDcz/Nzc4ODcwMDAw.jpeg"),
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Let's Get Started!",
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8.0),
                const Text(
                  "Let's dive into your account",
                  style: TextStyle(
                    fontSize: 16.0,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24.0),
                getListTile(
                    icon: Icons.g_mobiledata, text: "Continue with Google"),
                const SizedBox(height: 8.0),
                getListTile(icon: Icons.apple, text: "Continue with Apple"),
                const SizedBox(height: 8.0),
                getListTile(
                    icon: Icons.facebook, text: "Continue with Facebook"),
                const SizedBox(height: 8.0),
                getListTile(
                    icon: Icons.airplane_ticket_outlined,
                    text: "Continue with Twitter"),
                const SizedBox(height: 100.0),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminDashboard(),
                      ),
                    );
                  },
                  style: const ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(Colors.blueAccent),
                  ),
                  child: const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        "Login",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Privacy Policy",
                        style: TextStyle(fontSize: 12.0, color: Colors.grey),
                      ),
                    ),
                    const Text(
                      " · ",
                      style: TextStyle(fontSize: 12.0, color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Terms of Service",
                        style: TextStyle(fontSize: 12.0, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget getListTile({required IconData icon, required String text}) {
    return ListTile(
      tileColor: Colors.black12,
      shape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide(color: Colors.grey),
      ),
      leading: Icon(
        icon,
        color: Colors.white,
      ),
      title: Center(
        child: Text(
          text,
          style: TextStyle(color: Colors.white),
        ),
      ),
      onTap: () {
        // Handle Google sign-in
      },
    );
  }
}
