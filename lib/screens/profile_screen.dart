import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/app_scope.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_art.dart';
import '../widgets/profile_widget.dart';

/// Профіль: розгорнутий [ProfileWidget], редагування з валідацією,
/// список обраних товарів.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context, User user) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => _EditProfileDialog(user: user));
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профіль збережено')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    if (user == null) return const Center(child: CircularProgressIndicator());
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(Insets.l),
      children: [
        ProfileWidget(user: user, onEditPressed: () => _edit(context, user)),
        const SizedBox(height: Insets.l),
        Text('Обране (${state.favoriteProducts.length})', style: text.titleMedium),
        const SizedBox(height: Insets.s),
        if (state.favoriteProducts.isEmpty)
          const Text('Проведіть пальцем по картці товару, щоб додати його сюди.'),
        for (final p in state.favoriteProducts)
          Card(
            margin: const EdgeInsets.only(bottom: Insets.s),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.s),
                child: SizedBox.square(dimension: 44, child: ProductArt(product: p, iconSize: 24)),
              ),
              title: Text(p.title),
              subtitle: Text(p.priceLabel),
              trailing: IconButton(tooltip: 'Прибрати з обраного', onPressed: () => state.toggleFavorite(p), icon: const Icon(Icons.close)),
            ),
          ),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final User user;
  const _EditProfileDialog({required this.user});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.user.name);
  late final TextEditingController _email = TextEditingController(text: widget.user.email);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 600)); // імітація запиту PUT /api/me
    if (!mounted) return;
    final error = AppScope.read(context).updateProfile(name: _name.text, email: _email.text);
    if (error != null) {
      setState(() => _saving = false);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Редагування профілю'),
      content: Form(
        key: _form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Ім\'я'), validator: User.validateName),
          const SizedBox(height: Insets.m),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            validator: User.validateEmail,
          ),
        ]),
      ),
      actions: [
        CustomButton(text: 'Скасувати', style: CustomButtonStyle.outline, onPressed: _saving ? null : () => Navigator.of(context).pop(false)),
        CustomButton(text: 'Зберегти', icon: const Icon(Icons.save_outlined), isLoading: _saving, onPressed: _save),
      ],
    );
  }
}
