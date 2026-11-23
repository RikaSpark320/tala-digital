import 'package:flutter/material.dart';

import '../core/utils.dart';
import '../models/user_model.dart';

/// Campo de correo del titular con botón para elegir de la lista de ciudadanos registrados.
class CiudadanoEmailField extends StatelessWidget {
  const CiudadanoEmailField({
    super.key,
    required this.controller,
    required this.ciudadanos,
    this.onSelected,
    this.label = 'Correo del titular',
  });

  final TextEditingController controller;
  final Stream<List<UserModel>> ciudadanos;
  final ValueChanged<UserModel>? onSelected;
  final String label;

  Future<void> _pick(BuildContext context, List<UserModel> list) async {
    final selected = await showModalBottomSheet<UserModel>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _CiudadanoSheet(list: list),
    );
    if (selected != null) {
      controller.text = selected.email;
      onSelected?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: ciudadanos,
      builder: (context, snap) {
        final list = snap.data ?? const <UserModel>[];
        return TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.alternate_email),
            suffixIcon: IconButton(
              tooltip: 'Elegir ciudadano',
              icon: const Icon(Icons.people_alt_outlined),
              onPressed: list.isEmpty ? null : () => _pick(context, list),
            ),
          ),
          validator: Validators.email,
        );
      },
    );
  }
}

class _CiudadanoSheet extends StatefulWidget {
  const _CiudadanoSheet({required this.list});
  final List<UserModel> list;

  @override
  State<_CiudadanoSheet> createState() => _CiudadanoSheetState();
}

class _CiudadanoSheetState extends State<_CiudadanoSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.list
        .where((u) => u.email.contains(_q.toLowerCase()) || u.nombre.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: true,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por nombre o correo'),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final u = filtered[i];
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(u.nombre),
                    subtitle: Text(u.email),
                    onTap: () => Navigator.pop(context, u),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
