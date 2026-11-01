import 'package:material_ui/material_ui.dart';

class Following extends StatefulWidget{
  const Following({super.key});
  
  @override
  State<Following> createState() => _Following();
}

class _Following extends State<Following>{
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Texto de siguiendo"),
      ],
    );
  }
}