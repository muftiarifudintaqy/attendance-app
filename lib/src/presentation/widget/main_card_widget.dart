import 'package:flutter/material.dart';
import 'package:checkin/src/presentation/styles/color_style.dart';

class MainCard extends StatelessWidget {
  final String grade;
  final String name;
  final String idNumber;
  final int presence;
  final int absence;

  const MainCard({super.key, required this.grade, required this.name, required this.idNumber, required this.presence, required this.absence});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ColorStyle.tealGreenDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        // height: 174,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 18),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ColorStyle.white),
                  ),
                  const SizedBox(height: 4,),
                  Text(
                    '$grade | $idNumber',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ColorStyle.white),
                  ),
                  const SizedBox(height: 8,),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}