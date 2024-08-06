import 'package:flutter/material.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Color(0xFFE5E5E5),
        body: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              buildHeader(),
              buildContent(),
              buildPaymentMonth(),
              _buildSalaryBreakdown(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Padding(
            padding: EdgeInsetsDirectional.fromSTEB(13, 0, 0, 0),
            child: IconButton(
                onPressed: () {}, icon: Icon(Icons.arrow_back_ios_new))),
        Spacer(), // Adds space to push the next icon to the right
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 13, 0),
          child: IconButton(
            icon: Icon(
              Icons.account_circle,
              color: Colors.black,
              size: 24,
            ),
            onPressed: () {
              print('Account IconButton pressed ...');
            },
          ),
        ),
      ],
    );
  }

  Widget buildContent() {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(20, 50, 0, 0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Text(
                'NILAY\nD.',
                textAlign: TextAlign.start,
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.check,
                        color: Colors.black,
                        size: 24,
                      ),
                      onPressed: () {
                        print('Check IconButton pressed ...');
                      },
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(8, 0, 0, 0),
                      child: Text(
                        'ToMoj',
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 50, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      '3+',
                      textAlign: TextAlign.start,
                    ),
                    Text(
                      'Years',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(60, 20, 0, 0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.5,
            height: 291,
            decoration: BoxDecoration(
              color: Colors.transparent,
              image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(
                  'assets/images/Screenshot_2024-07-10_175111-removebg-preview.png',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPaymentMonth() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.25,
      decoration: BoxDecoration(
        color: Color(0x1A4B39EF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(50),
          topRight: Radius.circular(50),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(20, 30, 20, 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment\nMonth',
              textAlign: TextAlign.start,
            ),
            SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildMonthBox('Jan', Color(0xFFC8B6FF)),
                buildMonthBox('Feb', Color(0xFF9D4EDD)),
                buildMonthBox('Mar', Color(0xFFC8B6FF)),
                buildMonthBox('Apr', Color(0xFFC8B6FF)),
                buildMonthBox('May', Color(0xFFC8B6FF)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMonthBox(String month, Color color) {
    return Container(
      width: 60,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(
          month,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildSalaryBreakdown() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0x8BFBFAFF),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(15, 15, 15, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'This Month',
                  // style: GoogleFonts.readexPro(
                  //   fontSize: 16,
                  // ),
                ),
                Text(
                  '\$00,000.00',
                  // style: GoogleFonts.readexPro(
                  //   fontSize: 16,
                  // ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xC56818A5),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        topLeft: Radius.circular(24),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Basic salary',
                        // style: GoogleFonts.readexPro(
                        //   fontSize: 18,
                        // ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF9B72CF),
                    ),
                    child: Center(
                      child: Text(
                        'Tax',
                        // style: GoogleFonts.readexPro(
                        //   fontSize: 19,
                        // ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBCCBFD),
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'PF',
                        // style: GoogleFonts.readexPro(
                        //   fontSize: 18,
                        // ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
