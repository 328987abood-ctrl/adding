import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:adding/homePage.dart';
import 'AddApartement.dart';
import 'constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  String? _userType;
  final List<String> _userTypes = ['مستأجر', 'مؤجر'];

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();

  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  final ImagePicker _picker = ImagePicker();
  File? _idImage;
  File? _profileImage;

  String? _firstNameError;
  String? _lastNameError;
  String? _userTypeError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _dateError;
  String? _idImageError;
  String? _profileImageError;

  static final RegExp _phoneRegExp = RegExp(r'^09[0-9]{8}$');

  void _validateAll() {
    setState(() {
      _firstNameError =
      _firstNameController.text.trim().isEmpty ? 'الرجاء إدخال الاسم الأول' : null;
      _lastNameError =
      _lastNameController.text.trim().isEmpty ? 'الرجاء إدخال اسم العائلة' : null;
      _userTypeError = _userType == null ? 'الرجاء اختيار نوع الحساب' : null;
      _phoneError = !_phoneRegExp.hasMatch(_phoneController.text.trim())
          ? 'رقم الهاتف يجب أن يبدأ بـ09 ويتكون من 10 أرقام'
          : null;
      _passwordError = _passwordController.text.isEmpty
          ? 'الرجاء إدخال كلمة المرور'
          : (_passwordController.text.length < 6 ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : null);
      _confirmPasswordError = _confirmPasswordController.text.isEmpty
          ? 'الرجاء تأكيد كلمة المرور'
          : (_passwordController.text != _confirmPasswordController.text
          ? 'كلمة المرور غير متطابقة'
          : null);
      _dateError = _dateController.text.isEmpty ? 'الرجاء اختيار تاريخ الميلاد' : null;
      _idImageError = _idImage == null ? 'الرجاء رفع صورة الهوية' : null;
      _profileImageError = _profileImage == null ? 'الرجاء رفع الصورة الشخصية' : null;
    });
  }

  bool get _isFormValid =>
      _firstNameError == null &&
          _lastNameError == null &&
          _userTypeError == null &&
          _phoneError == null &&
          _passwordError == null &&
          _confirmPasswordError == null &&
          _dateError == null &&
          _idImageError == null &&
          _profileImageError == null;

  Future<void> _pickIdImage() async {
    if (_isLoading) return;
    final XFile? image =
    await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) setState(() => _idImage = File(image.path));
  }

  Future<void> _pickProfileImage() async {
    if (_isLoading) return;
    final XFile? image =
    await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) setState(() => _profileImage = File(image.path));
  }

  Future<void> _selectDate(BuildContext context) async {
    if (_isLoading) return;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = "${picked.year}/${picked.month}/${picked.day}";
      });
    }
  }

  Widget _buildInputField({
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool showPassword = false,
    TextInputType keyboardType = TextInputType.text,
    VoidCallback? onTap,
    TextEditingController? controller,
    bool readOnly = false,
    String? errorText,
    VoidCallback? togglePassword,
  }) {
    return Column(
      children: [
        TextField(
          controller: controller,
          obscureText: isPassword && !showPassword,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textAlign: TextAlign.right,
          onTap: onTap,
          onChanged: (_) => _validateAll(),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: darkTextColor.withOpacity(0.5)),
            prefixIcon: Icon(icon, color: darkTextColor.withOpacity(0.7)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            errorText: errorText,
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(showPassword ? Icons.visibility : Icons.visibility_off,
                  color: darkTextColor.withOpacity(0.7)),
              onPressed: togglePassword,
            )
                : null,
          ),
          style: const TextStyle(color: darkTextColor),
        ),
        const SizedBox(height: 5),
      ],
    );
  }

  Widget _buildUserTypeDropdown() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButtonFormField<String>(
            value: _userType,
            decoration: InputDecoration(
              hintText: 'اختر نوع الحساب',
              hintStyle: TextStyle(color: darkTextColor.withOpacity(0.5)),
              prefixIcon: Icon(Icons.person_pin, color: darkTextColor.withOpacity(0.7)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              errorText: _userTypeError,
            ),
            items: _userTypes
                .map((value) => DropdownMenuItem(
              value: value,
              child: Text(value, style: const TextStyle(color: darkTextColor)),
            ))
                .toList(),
            onChanged: _isLoading ? null : (value) => setState(() => _userType = value),
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }

  Widget _buildImageUploadArea(String title, IconData icon,
      {required VoidCallback onPick, File? image, String? errorText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: darkTextColor.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(title, style: const TextStyle(color: darkTextColor, fontSize: 16)),
                  const SizedBox(width: 10),
                  Icon(icon, color: darkTextColor.withOpacity(0.7)),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : onPick,
                icon: Icon(Icons.upload_file,
                    color: _isLoading ? buttonColor.withOpacity(0.5) : buttonColor),
                label: Text(
                  'اختر ملف',
                  style: TextStyle(
                      color: _isLoading ? buttonColor.withOpacity(0.5) : buttonColor),
                ),
              ),
              if (image != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Image.file(image, height: 120, fit: BoxFit.cover),
                ),
            ],
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 5, right: 5),
            child: Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ),
        const SizedBox(height: 5),
      ],
    );
  }

  Future<void> _handleSignUp(BuildContext context) async {
    _validateAll();
    if (!_isFormValid) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تسجيل الدخول بنجاح كـ $_userType'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      if (_userType == 'مؤجر') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AddApartmentScreen(),
          ),
        );
      } else if (_userType == 'مستأجر') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ApartmentBookingScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('حدث خطأ أثناء تسجيل الدخول'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildMainButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: _isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor:
        _isLoading ? accentColor.withOpacity(0.7) : accentColor,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      child: _isLoading
          ? Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          SizedBox(
            width: 30,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          SizedBox(width: 10),
          Text(
            'جاري المعالجة...',
            style: TextStyle(fontSize: 18, color: Colors.white ),

          ),
        ],
      )
          : Container(
        width: 250,
            height: 25,
            child: Center(
              child: Text(
                      text,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: primaryBackgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: screenHeight * 0.35,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoading ? null : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                          label: Text('العودة لتسجيل الدخول', style: TextStyle(color: buttonColor, fontSize: 16)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [
                        Icon(Icons.home_work, size: 150, color: accentColor),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: cardBackgroundColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    _buildInputField(
                        hintText: 'الاسم الأول',
                        icon: Icons.person,
                        controller: _firstNameController,
                        errorText: _firstNameError),
                    const SizedBox(height: 10),
                    _buildInputField(
                        hintText: 'اسم العائلة',
                        icon: Icons.person_outline,
                        controller: _lastNameController,
                        errorText: _lastNameError),
                    const SizedBox(height: 10),
                    _buildUserTypeDropdown(),
                    const SizedBox(height: 10),
                    _buildInputField(
                        hintText: 'رقم الهاتف',
                        icon: Icons.phone,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        errorText: _phoneError),
                    const SizedBox(height: 10),
                    _buildInputField(
                        hintText: 'كلمة المرور',
                        icon: Icons.lock,
                        isPassword: true,
                        showPassword: _showPassword,
                        controller: _passwordController,
                        errorText: _passwordError,
                        togglePassword: () => setState(() => _showPassword = !_showPassword)),
                    const SizedBox(height: 10),
                    _buildInputField(
                        hintText: 'تأكيد كلمة المرور',
                        icon: Icons.lock,
                        isPassword: true,
                        showPassword: _showConfirmPassword,
                        controller: _confirmPasswordController,
                        errorText: _confirmPasswordError,
                        togglePassword: () => setState(() => _showConfirmPassword = !_showConfirmPassword)),
                    const SizedBox(height: 10),
                    _buildInputField(
                        controller: _dateController,
                        hintText: 'تاريخ الميلاد',
                        icon: Icons.calendar_today,
                        readOnly: true,
                        onTap: () => _selectDate(context),
                        errorText: _dateError),
                    const SizedBox(height: 10),
                    _buildImageUploadArea('صورة الهوية الوطنية (أمامية)', Icons.credit_card,
                        onPick: _pickIdImage, image: _idImage, errorText: _idImageError),
                    const SizedBox(height: 10),
                    _buildImageUploadArea('صورة شخصية (للملف الشخصي)', Icons.camera_alt,
                        onPick: _pickProfileImage, image: _profileImage, errorText: _profileImageError),
                    const SizedBox(height: 30),
                    _buildMainButton(
                      text: 'إنشاء حساب جديد',
                      onPressed: () => _handleSignUp(context),
                    ),

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
