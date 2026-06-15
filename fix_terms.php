<?php
function replaceInFile($filePath, $search, $replace, $addImport = null) {
    $content = file_get_contents($filePath);
    if ($content === false) return;
    
    $content = str_replace($search, $replace, $content);
    
    if ($addImport && strpos($content, $addImport) === false) {
        // Insert import at the top
        $content = preg_replace('/^(import .*?;)$/m', "$1\n" . $addImport, $content, 1);
    }
    
    file_put_contents($filePath, $content);
}

// 1. Fix pro_screen.dart
$proScreenFile = "lib/screens/pro/pro_screen.dart";
$proSearch = "_showPolicyModal(context, app.t('Terms of Service'))";
$proReplace = "PolicyModal.show(context, PolicyType.terms)";
replaceInFile($proScreenFile, $proSearch, $proReplace, "import '../../widgets/policy_modal.dart';");

$proSearch2 = "_showPolicyModal(context, app.t('Privacy Policy'))";
$proReplace2 = "PolicyModal.show(context, PolicyType.privacy)";
replaceInFile($proScreenFile, $proSearch2, $proReplace2);

// 2. Fix login_screen.dart
$loginScreenFile = "lib/screens/auth/login_screen.dart";
$loginSearch = "                      Text(
                        app.t('By continuing, you agree to our Terms of Service and Privacy Policy.'),
                        style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
                        textAlign: TextAlign.center,
                      ),";
$loginReplace = "                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4), height: 1.5),
                          children: [
                            TextSpan(text: app.t('By continuing, you agree to our ') + ' '),
                            TextSpan(
                              text: app.t('Terms of Service'),
                              style: const TextStyle(color: Color(0xFF60A5FA), decoration: TextDecoration.underline),
                              recognizer: \flutter\gestures\TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.terms),
                            ),
                            TextSpan(text: ' ' + app.t('and') + ' '),
                            TextSpan(
                              text: app.t('Privacy Policy'),
                              style: const TextStyle(color: Color(0xFF60A5FA), decoration: TextDecoration.underline),
                              recognizer: \flutter\gestures\TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.privacy),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),";
// Note: we need to import TapGestureRecognizer. It's in 'package:flutter/gestures.dart'
replaceInFile($loginScreenFile, $loginSearch, str_replace('\flutter\gestures\\', '', $loginReplace), "import 'package:flutter/gestures.dart';\nimport '../../widgets/policy_modal.dart';");


// 3. Fix login_modal.dart
$loginModalFile = "lib/widgets/modals/login_modal.dart";
$loginModalSearch = "        GestureDetector(
          onTap: () {},
          child: const Text('Terms of Service', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),
        const Text('and', style: TextStyle(color: Color(0xFF888888), fontSize: 11)),
        GestureDetector(
          onTap: () {},
          child: const Text('Privacy Policy', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),";
$loginModalReplace = "        GestureDetector(
          onTap: () => PolicyModal.show(context, PolicyType.terms),
          child: const Text('Terms of Service', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),
        const Text('and', style: TextStyle(color: Color(0xFF888888), fontSize: 11)),
        GestureDetector(
          onTap: () => PolicyModal.show(context, PolicyType.privacy),
          child: const Text('Privacy Policy', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),";
replaceInFile($loginModalFile, $loginModalSearch, $loginModalReplace, "import '../../widgets/policy_modal.dart';");

// Check phone_login_modal.dart if it has terms
$phoneModalFile = "lib/widgets/modals/phone_login_modal.dart";
if (file_exists($phoneModalFile)) {
    replaceInFile($phoneModalFile, $loginModalSearch, $loginModalReplace, "import '../../widgets/policy_modal.dart';");
}

echo "Terms fixes applied successfully!\n";
