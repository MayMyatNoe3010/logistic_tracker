import 'package:flutter/material.dart';

import '../../domain/entities/driver_entity.dart';

class AssignDriverDialog extends StatelessWidget {
  const AssignDriverDialog({super.key, required this.drivers});

  final List<DriverEntity> drivers;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign Driver'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: drivers.length,
          itemBuilder: (context, index) {
            final d = drivers[index];
            return ListTile(
              title: Text(d.name),
              subtitle: Text(d.phone ?? ''),
              onTap: () => Navigator.of(context).pop(d),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
