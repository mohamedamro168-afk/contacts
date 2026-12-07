import 'dart:io';

import 'package:contacts/core/utils/app_assets.dart';
import 'package:contacts/core/utils/app_color.dart';
import 'package:contacts/core/utils/app_validator.dart';
import 'package:contacts/models/contact_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddContactBottomSheet extends StatefulWidget {
  final ValueChanged<ContactModel> onAddContact;

  const AddContactBottomSheet({super.key, required this.onAddContact});

  @override
  State<AddContactBottomSheet> createState() => _AddContactBottomSheetState();
}

class _AddContactBottomSheetState extends State<AddContactBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final ValueNotifier<File?> _selectedImageNotifier = ValueNotifier<File?>(null);
  final ValueNotifier<String?> _selectedAssetNotifier =
      ValueNotifier<String?>(null);
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _selectedImageNotifier.dispose();
    _selectedAssetNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      _selectedAssetNotifier.value = null;
      _selectedImageNotifier.value = File(pickedFile.path);
    }
  }

  void _selectAssetImage(String assetPath) {
    _selectedImageNotifier.value = null;
    _selectedAssetNotifier.value = assetPath;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onAddContact(
      ContactModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        image: _selectedImageNotifier.value,
        assetImage: _selectedAssetNotifier.value,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppColor.gold, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListenableBuilder(
                        listenable: Listenable.merge([
                          _selectedImageNotifier,
                          _selectedAssetNotifier,
                        ]),
                        builder: (context, _) {
                          final imageFile = _selectedImageNotifier.value;
                          final assetImage = _selectedAssetNotifier.value;
                          if (imageFile != null) {
                            return Image.file(imageFile, fit: BoxFit.cover);
                          }
                          if (assetImage != null) {
                            return Image.asset(assetImage, fit: BoxFit.cover);
                          }
                          return Image.asset(
                            AppAssets.imagePlaceholder,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PreviewText(
                          controller: _nameController,
                          fallback: 'User Name',
                        ),
                        const Divider(color: AppColor.gold),
                        _PreviewText(
                          controller: _emailController,
                          fallback: 'example@email.com',
                        ),
                        const Divider(color: AppColor.gold),
                        _PreviewText(
                          controller: _phoneController,
                          fallback: '+20000000000',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String?>(
                valueListenable: _selectedAssetNotifier,
                builder: (context, selectedAsset, _) {
                  return SizedBox(
                    height: 52,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppAssets.contactImages.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final assetPath = AppAssets.contactImages[index];
                        final isSelected = selectedAsset == assetPath;
                        return GestureDetector(
                          onTap: () => _selectAssetImage(assetPath),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.gold
                                    : AppColor.gold.withValues(alpha: 0.35),
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(assetPath, fit: BoxFit.cover),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                hintText: 'Enter User Name',
                validator: AppValidator.nameValidator,
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 10),
              _buildTextField(
                controller: _emailController,
                hintText: 'Enter User Email',
                validator: AppValidator.emailValidator,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              _buildTextField(
                controller: _phoneController,
                hintText: 'Enter User Phone',
                validator: AppValidator.phoneValidator,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.gold,
                  foregroundColor: AppColor.darkBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Enter user',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required FormFieldValidator<String> validator,
    required TextInputType keyboardType,
  }) {
    const borderSide = BorderSide(color: AppColor.gold, width: 1.5);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: borderSide,
    );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColor.gold, fontSize: 16),
      cursorColor: AppColor.gold,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColor.lightBlue, fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColor.red, width: 1.5),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColor.red, width: 1.5),
        ),
      ),
    );
  }
}

class _PreviewText extends StatelessWidget {
  final TextEditingController controller;
  final String fallback;

  const _PreviewText({required this.controller, required this.fallback});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final text = value.text.trim();
        return Text(
          text.isEmpty ? fallback : text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColor.gold,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }
}
