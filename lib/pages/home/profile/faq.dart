import 'package:flutter/material.dart';

class Faq extends StatefulWidget {
  const Faq({super.key});

  @override
  State<Faq> createState() => _FaqState();
}

class _FaqState extends State<Faq> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('FAQ\'s',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 32),
                  ExpansionTile(trailing: Icon(Icons.add), title: Text('What is credit score? '), children: <Widget>[
                    ListTile(
                        subtitle: Text(
                            'A credit score is a number that summarizes the historical credit information on a credit report. The number reflects the likelihood that you will become delinquent on a loan or a credit obligation in the future.'))
                  ]),
                  ExpansionTile(trailing: Icon(Icons.add), title: Text('What is Generic score? '), children: <Widget>[
                    ListTile(
                        subtitle: Text(
                            'Generic score is a credit score developed by TransUnion. This score uses a formula from all data points resulting in a more accurate and consistent picture of your credit history.'))
                  ]),
                  ExpansionTile(trailing: Icon(Icons.add), title: Text('Why don\'t I have credit score?'), children: <Widget>[
                    ListTile(
                        subtitle: Text(
                            'Credit score model can\'t generate score without enough credit information. If you have little or no credit history, you probably will not have a credit score available.'))
                  ]),
                  ExpansionTile(trailing: Icon(Icons.add), title: Text('What are score factors?'), children: <Widget>[
                    ListTile(
                        subtitle: Text(
                            'Score factors or score factor codes are provided with a credit score to explain how items in your credit report influenced the score. Those codes can help you understand which items had the greatest impact.'))
                  ]),
                  ExpansionTile(trailing: Icon(Icons.add), title: Text('How often do credit scores change?'), children: <Widget>[
                    ListTile(
                        subtitle: Text(
                            'Your credit score changes as your credit report changes. Therefore, it can change often since new information is added to your credit report all the time.'))
                  ]),
                ]))));
  }
}
