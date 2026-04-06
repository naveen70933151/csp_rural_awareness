import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/enhanced_language_service.dart';
import '../services/otp_service.dart';
import '../models/user_model.dart';
import '../utils/app_colors.dart';
import 'home_screen.dart';
import 'simple_signup_screen.dart';

class SimpleLoginScreen extends StatefulWidget {
  const SimpleLoginScreen({super.key});

  @override
  State<SimpleLoginScreen> createState() => _SimpleLoginScreenState();
}

class _SimpleLoginScreenState extends State<SimpleLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _adminCodeController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _otpSent = false;
  bool _otpVerified = false;
  bool _sendingOTP = false;
  String? _lastOTPEmail;

  // Role selection
  UserRole? _selectedRole;
  bool _showLoginForm = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _adminCodeController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    setState(() {
      _selectedRole = role;
      if (role == UserRole.guest) {
        _showLoginForm = false;
        _handleGuestLogin();
      } else {
        _showLoginForm = true;
        _animationController.forward(from: 0);
      }
    });
  }

  void _goBackToRoleSelection() {
    setState(() {
      _showLoginForm = false;
      _selectedRole = null;
      _emailController.clear();
      _passwordController.clear();
      _adminCodeController.clear();
      _otpSent = false;
      _otpVerified = false;
      _lastOTPEmail = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 600;

    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWideScreen ? 500 : double.infinity,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAppHeader(),
                  const SizedBox(height: 24),
                  if (!_showLoginForm) ...[
                    _buildRoleSelectionTitle(),
                    const SizedBox(height: 16),
                    _buildRoleCards(),
                    const SizedBox(height: 20),
                    _buildLanguageToggle(),
                  ] else ...[
                    _buildLoginForm(),
                  ],
                  const SizedBox(height: 16),
                  if (!_showLoginForm) _buildTestCredentials(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.agriculture, size: 50, color: AppColors.primaryGreen),
          const SizedBox(height: 8),
          Consumer<LanguageService>(
            builder: (context, lang, _) => Text(
              lang.getTextDual(
                english: 'Government Awareness Platform',
                telugu: 'ప్రభుత్వ అవగాహన వేదిక',
              ),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          Consumer<LanguageService>(
            builder: (context, lang, _) => Text(
              lang.getTextDual(
                english: 'Choose your login type to continue',
                telugu: 'కొనసాగించడానికి మీ లాగిన్ రకాన్ని ఎంచుకోండి',
              ),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelectionTitle() {
    return Consumer<LanguageService>(
      builder: (context, lang, _) => Text(
        lang.getTextDual(
          english: 'Select Your Role',
          telugu: 'మీ పాత్రను ఎంచుకోండి',
        ),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildRoleCards() {
    return Consumer<LanguageService>(
      builder: (context, lang, _) {
        final isEn = lang.currentLanguageCode == 'en';
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.farmer,
                    title: isEn ? 'Farmer / Citizen' : 'రైతు / పౌరుడు',
                    subtitle: isEn
                        ? 'Access portals, services & chatbot'
                        : 'పోర్టల్‌లు, సేవలు & చాట్‌బాట్',
                    icon: Icons.agriculture,
                    color: const Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.csc,
                    title: isEn ? 'CSC / Volunteer' : 'CSC / వలంటీర్',
                    subtitle: isEn
                        ? 'Help farmers navigate portals'
                        : 'రైతులకు పోర్టల్ నావిగేషన్',
                    icon: Icons.support_agent,
                    color: const Color(0xFF2196F3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.admin,
                    title: isEn ? 'Administrator' : 'అడ్మినిస్ట్రేటర్',
                    subtitle: isEn
                        ? 'System management & users'
                        : 'సిస్టమ్ నిర్వహణ & వినియోగదారులు',
                    icon: Icons.admin_panel_settings,
                    color: const Color(0xFFFF5722),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildRoleCard(
                    role: UserRole.guest,
                    title: isEn ? 'Guest' : 'అతిథి',
                    subtitle: isEn
                        ? 'Browse without an account'
                        : 'ఖాతా లేకుండా బ్రౌజ్ చేయండి',
                    icon: Icons.person_outline,
                    color: const Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildRoleCard({
    required UserRole role,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => _selectRole(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withOpacity(0.3)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                role == UserRole.guest ? 'Browse →' : 'Login / Register →',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    if (_selectedRole == null) return const SizedBox.shrink();
    final roleColor = _getRoleColor(_selectedRole!);
    final roleIcon = _getRoleIcon(_selectedRole!);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                // Back arrow + role badge
                Row(
                  children: [
                    GestureDetector(
                      onTap: _goBackToRoleSelection,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.arrow_back, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: roleColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(roleIcon, color: roleColor, size: 18),
                          const SizedBox(width: 6),
                          Consumer<LanguageService>(
                            builder: (context, lang, _) {
                              final isEn = lang.currentLanguageCode == 'en';
                              return Text(
                                isEn
                                    ? _selectedRole!.displayName
                                    : _selectedRole!.displayNameTelugu,
                                style: TextStyle(
                                  color: roleColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Consumer<LanguageService>(
                  builder: (context, lang, _) => Text(
                    lang.getTextDual(
                      english: _getLoginTitle(),
                      telugu: _getLoginTitleTelugu(),
                    ),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email
                      Consumer<LanguageService>(
                        builder: (context, lang, _) => TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: lang.getTextDual(
                              english: 'Email',
                              telugu: 'ఇమెయిల్',
                            ),
                            prefixIcon:
                                Icon(Icons.email_outlined, color: roleColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: roleColor, width: 2),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return lang.getTextDual(
                                english: 'Email is required',
                                telugu: 'ఇమెయిల్ అవసరం',
                              );
                            }
                            if (!value.contains('@')) {
                              return lang.getTextDual(
                                english: 'Invalid email format',
                                telugu: 'చెల్లని ఇమెయిల్ ఫార్మాట్',
                              );
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Password
                      Consumer<LanguageService>(
                        builder: (context, lang, _) => TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: lang.getTextDual(
                              english: 'Password',
                              telugu: 'పాస్‌వర్డ్',
                            ),
                            prefixIcon:
                                Icon(Icons.lock_outline, color: roleColor),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(
                                    () => _obscurePassword = !_obscurePassword);
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: roleColor, width: 2),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return lang.getTextDual(
                                english: 'Password is required',
                                telugu: 'పాస్‌వర్డ్ అవసరం',
                              );
                            }
                            return null;
                          },
                        ),
                      ),
                      // Admin security code (OTP)
                      if (_selectedRole == UserRole.admin) ...[
                        const SizedBox(height: 14),
                        Consumer<LanguageService>(
                          builder: (context, lang, _) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _adminCodeController,
                                      enabled: _otpSent,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      decoration: InputDecoration(
                                        labelText: lang.getTextDual(
                                          english: 'Admin Security Code (OTP)',
                                          telugu: 'అడ్మిన్ భద్రతా కోడ్ (OTP)',
                                        ),
                                        prefixIcon: Icon(Icons.security,
                                            color: roleColor),
                                        counterText: '',
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                              color: roleColor, width: 2),
                                        ),
                                        suffixIcon: _otpVerified
                                            ? const Icon(Icons.check_circle,
                                                color: Colors.green)
                                            : null,
                                      ),
                                      validator: (value) {
                                        if (_selectedRole == UserRole.admin &&
                                            (value == null || value.isEmpty)) {
                                          return lang.getTextDual(
                                            english:
                                                'Security code is required for admin',
                                            telugu:
                                                'అడ్మిన్ కోసం భద్రతా కోడ్ అవసరం',
                                          );
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed: _sendingOTP ||
                                              (_otpSent &&
                                                  !OTPService.instance
                                                      .canResendOTP(
                                                          _emailController.text
                                                              .trim()))
                                          ? null
                                          : () => _sendAdminOTP(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: roleColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: _sendingOTP
                                          ? const SizedBox(
                                              height: 18,
                                              width: 18,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              _otpSent
                                                  ? lang.getTextDual(
                                                      english: 'Resend',
                                                      telugu: 'మళ్ళీ పంపు')
                                                  : lang.getTextDual(
                                                      english: 'Send OTP',
                                                      telugu: 'OTP పంపు'),
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _otpSent
                                    ? lang.getTextDual(
                                        english:
                                            'OTP sent to your admin email. Check console for demo.',
                                        telugu:
                                            'OTP మీ అడ్మిన్ ఇమెయిల్‌కు పంపబడింది.',
                                      )
                                    : lang.getTextDual(
                                        english:
                                            'Enter email first, then click Send OTP to receive security code',
                                        telugu:
                                            'ముందు ఇమెయిల్ నమోదు చేసి, OTP పంపు క్లిక్ చేయండి',
                                      ),
                                style: TextStyle(
                                    fontSize: 11,
                                    color: _otpSent
                                        ? Colors.green[700]
                                        : Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: roleColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Consumer<LanguageService>(
                                  builder: (context, lang, _) => Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(roleIcon, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        lang.getTextDual(
                                          english:
                                              'Login as ${_selectedRole!.displayName}',
                                          telugu:
                                              '${_selectedRole!.displayNameTelugu} గా లాగిన్',
                                        ),
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Sign Up (for all roles except guest)
                      if (_selectedRole != UserRole.guest) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => SimpleSignupScreen(
                                          defaultRole: _selectedRole!,
                                        ),
                                      ),
                                    );
                                  },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: roleColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Consumer<LanguageService>(
                              builder: (context, lang, _) => Text(
                                lang.getTextDual(
                                  english: 'Create New Account',
                                  telugu: 'కొత్త ఖాతా సృష్టించండి',
                                ),
                                style:
                                    TextStyle(fontSize: 14, color: roleColor),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Guest shortcut
                      TextButton(
                        onPressed: _handleGuestLogin,
                        child: Consumer<LanguageService>(
                          builder: (context, lang, _) => Text(
                            lang.getTextDual(
                              english: 'Continue as Guest →',
                              telugu: 'అతిథిగా కొనసాగండి →',
                            ),
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildLanguageToggle(),
        ],
      ),
    );
  }

  Widget _buildLanguageToggle() {
    return Consumer<LanguageService>(
      builder: (context, languageService, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                languageService.getTextDual(
                  english: 'Language:',
                  telugu: 'భాష:',
                ),
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: languageService.currentLanguageCode,
                  underline: const SizedBox(),
                  isDense: true,
                  items:
                      languageService.supportedLanguageCodes.map((String code) {
                    return DropdownMenuItem<String>(
                      value: code,
                      child: Text(
                        '${languageService.getLanguageName(code)} (${languageService.getNativeLanguageName(code)})',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? val) {
                    if (val != null) languageService.changeLanguage(val);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTestCredentials() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Consumer<LanguageService>(
        builder: (context, lang, _) => Column(
          children: [
            Text(
              lang.getTextDual(
                english: 'Test Login Credentials:',
                telugu: 'టెస్ట్ లాగిన్ వివరాలు:',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            _buildCredentialRow(
              '🌾 Farmer',
              'user@test.com',
              'user123',
              const Color(0xFF4CAF50),
            ),
            const SizedBox(height: 4),
            _buildCredentialRow(
              '🏢 CSC',
              'csc@csp.gov.in',
              'csc123',
              const Color(0xFF2196F3),
            ),
            const SizedBox(height: 4),
            _buildCredentialRow(
              '🔐 Admin',
              'admin@csp.gov.in',
              'admin123 (OTP via email)',
              const Color(0xFFFF5722),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredentialRow(
      String label, String email, String pwd, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$email / $pwd',
            style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ========== Helpers ==========

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return const Color(0xFF4CAF50);
      case UserRole.csc:
        return const Color(0xFF2196F3);
      case UserRole.admin:
        return const Color(0xFFFF5722);
      case UserRole.guest:
        return const Color(0xFF9E9E9E);
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return Icons.agriculture;
      case UserRole.csc:
        return Icons.support_agent;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.guest:
        return Icons.person_outline;
    }
  }

  String _getLoginTitle() {
    switch (_selectedRole!) {
      case UserRole.farmer:
        return 'Farmer / Citizen Login';
      case UserRole.csc:
        return 'CSC / Volunteer Login';
      case UserRole.admin:
        return 'Admin Login';
      case UserRole.guest:
        return 'Guest Access';
    }
  }

  String _getLoginTitleTelugu() {
    switch (_selectedRole!) {
      case UserRole.farmer:
        return 'రైతు / పౌరుడు లాగిన్';
      case UserRole.csc:
        return 'CSC / వలంటీర్ లాగిన్';
      case UserRole.admin:
        return 'అడ్మిన్ లాగిన్';
      case UserRole.guest:
        return 'అతిథి యాక్సెస్';
    }
  }

  // ========== Login Handlers ==========

  Future<void> _sendAdminOTP() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _sendingOTP = true);

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final otp = OTPService.instance.generateOTP(email);
    _lastOTPEmail = email;

    setState(() {
      _otpSent = true;
      _sendingOTP = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('OTP sent to $email (Check debug console for demo: $otp)'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _handleGuestLogin() async {
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final result = await authService.loginAsGuest();

      if (result['success'] == true && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Guest login failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    // Admin security code verification via OTP
    if (_selectedRole == UserRole.admin) {
      if (!_otpSent) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Please send OTP first by clicking "Send OTP" button'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      final adminCode = _adminCodeController.text.trim();
      final otpResult = OTPService.instance.verifyOTP(
        _emailController.text.trim(),
        adminCode,
      );
      if (!otpResult['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(otpResult['message']),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      setState(() => _otpVerified = true);
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;

      print('Attempting login as ${_selectedRole!.name} with email: $email');

      // For demo - auto-create test users
      if (email == 'test@example.com' || email == 'user@test.com') {
        await authService.registerUser(
          name: 'Test Farmer',
          email: email,
          password: password,
          confirmPassword: password,
          phone: '1234567890',
          village: 'Test Village',
          district: 'Test District',
          state: 'Andhra Pradesh',
          role: UserRole.farmer,
        );
      }

      final result = await authService.loginUser(
        email: email,
        password: password,
      );

      if (result['success'] == true && mounted) {
        // Verify role matches for admin
        final loggedInUser = authService.currentUser;
        if (_selectedRole == UserRole.admin &&
            loggedInUser != null &&
            loggedInUser.role != UserRole.admin) {
          await authService.logout();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'This account does not have admin privileges. Use the correct login type.'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 4),
              ),
            );
          }
          setState(() => _isLoading = false);
          return;
        }

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ??
                'Login failed. Please check your credentials.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print('Login error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
