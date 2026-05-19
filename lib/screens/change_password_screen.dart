import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  final Color primary = const Color(0xFF00C9A7);

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleChangePassword() async {
    final current = _currentController.text.trim();
    final newPass = _newController.text.trim();
    final confirm = _confirmController.text.trim();

    if (current.isEmpty || newPass.isEmpty || confirm.isEmpty) {
      _showSnack("Vui lòng điền đầy đủ tất cả các trường");
      return;
    }
    if (newPass.length < 8) {
      _showSnack("Mật khẩu mới phải có ít nhất 8 ký tự");
      return;
    }
    if (newPass != confirm) {
      _showSnack("Mật khẩu xác nhận không khớp");
      return;
    }
    if (newPass == current) {
      _showSnack("Mật khẩu mới phải khác mật khẩu hiện tại");
      return;
    }

    setState(() => _isLoading = true);
    try {
      // ── PUT /api/auth/change-password ──
      await ApiService.changePassword(current, newPass);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Đổi mật khẩu thành công! ✅"),
          backgroundColor: primary,
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack("Lỗi kết nối server. Vui lòng thử lại.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Change Password",
          style: TextStyle(
              color: Color(0xFF1A1A2E),
              fontSize: 17,
              fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Current password ──
            _label("Current Password"),
            SizedBox(height: 8),
            _passField(
              controller: _currentController,
              hint: "Mật khẩu hiện tại",
              obscure: _obscureCurrent,
              onToggle: () =>
                  setState(() => _obscureCurrent = !_obscureCurrent),
            ),

            SizedBox(height: 20),

            // ── New password ──
            _label("New Password"),
            SizedBox(height: 8),
            _passField(
              controller: _newController,
              hint: "Mật khẩu mới (tối thiểu 8 ký tự)",
              obscure: _obscureNew,
              onToggle: () => setState(() => _obscureNew = !_obscureNew),
            ),

            SizedBox(height: 20),

            // ── Confirm password ──
            _label("Confirm New Password"),
            SizedBox(height: 8),
            _passField(
              controller: _confirmController,
              hint: "Nhập lại mật khẩu mới",
              obscure: _obscureConfirm,
              onToggle: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),

            SizedBox(height: 10),
            Text(
              "Mật khẩu phải có ít nhất 8 ký tự",
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
            ),

            Spacer(),

            // ── Update button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26)),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _handleChangePassword,
                child: _isLoading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        "UPDATE PASSWORD",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8),
                      ),
              ),
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600]),
      );

  Widget _passField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        prefixIcon:
            Icon(Icons.lock_outline, size: 17, color: Colors.grey[400]),
        suffixIcon: IconButton(
          icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 18,
              color: Colors.grey[400]),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
    );
  }
}