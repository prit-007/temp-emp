import 'package:flutter/material.dart';

class Page1 extends StatelessWidget {
  const Page1({super.key});

  @override
  Widget build(BuildContext context) {

    var screenWidth = MediaQuery.of(context).size.width;
    var screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.black54],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Welcome\n To\n EmployeePro",
              style: TextStyle(
                fontSize: 40,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 50,),
            Image.network(
              "https://imgs.search.brave.com/QGADtgig-lVsktNO63mybzHUA6SrxJGWyjQ05Frsj3k/rs:fit:500:0:0:0/g:ce/aHR0cHM6Ly9keW5h/bWljLmJyYW5kY3Jv/d2QuY29tL2Fzc2V0/L2xvZ28vMjYwNWM5/MGUtOWQ1MS00ZjEx/LTk1OWQtZDU2MTk1/ZWE1NmJhL2xvZ28t/c2VhcmNoLWdyaWQt/MXg_bG9nb1RlbXBs/YXRlVmVyc2lvbj0x/JnY9NjM4MjgyMDcz/Nzc4ODcwMDAw.jpeg",
              height: 200,
              width: 200,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 25,),
            Text(
              "Motto here",
              style: TextStyle(
                fontSize: 40,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
