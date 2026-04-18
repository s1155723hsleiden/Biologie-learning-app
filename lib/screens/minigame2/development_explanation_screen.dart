import 'package:flutter/material.dart';
import '../../const.dart';

class DevelopmentExplanationScreen extends StatelessWidget {
  const DevelopmentExplanationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Extra Uitleg",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Klik op een fase voor meer informatie:",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: headingColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _buildExplanationCard(
            context,
            "1",
            "Doelwit vinden",
            "Het opsporen van de biologische \"fout\" in het lichaam (zoals een gen of eiwit) die de ziekte veroorzaakt en aangepakt moet worden.",
          ),
          _buildExplanationCard(
            context,
            "2",
            "Werkzame stof vinden",
            "Het ontwerpen of selecteren van een molecuul dat precies op het gevonden doelwit past om de werking ervan te beïnvloeden.",
          ),
          _buildExplanationCard(
            context,
            "3",
            "Laboratorium onderzoek",
            "De eerste biologische tests buiten een levend organisme, uitgevoerd op losse cellen of weefsels in een gecontroleerde omgeving.",
          ),
          _buildExplanationCard(
            context,
            "4",
            "(Pre) Klinisch onderzoek",
            "Het testen van het medicijn op levende organismen of complexe modellen om te zien hoe een volledig lichaam met organen reageert.",
          ),
          _buildExplanationCard(
            context,
            "5",
            "Klinisch onderzoek",
            "De laatste fase waarbij het medicijn onder strikte controle wordt getest op menselijke vrijwilligers en patiënten voor de uiteindelijke goedkeuring.",
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationCard(BuildContext context, String number, String title, String description) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: primaryColor, width: 2),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            border: Border.all(color: primaryColor, width: 2),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: headingColor,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text(
              description,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
