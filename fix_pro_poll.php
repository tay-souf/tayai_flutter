<?php
$filePath = "lib/screens/pro/pro_screen.dart";
$content = file_get_contents($filePath);
$lines = explode("\n", $content);

$insertText = "  Future<void> _initiateCheckout(int planId, String gateway, AppState app) async {
    Navigator.pop(context); // Close modal
    
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator())
    );

    try {
      final sessionId = await _paymentService.checkout(
        planId: planId, 
        gateway: gateway,
        billingCycle: _billingCycle,
      );
      
      if (sessionId != null) {
        // Poll for payment success for up to 2 minutes
        bool verified = false;
        for (int i = 0; i < 40; i++) {
          try {
            verified = await _paymentService.verifySession(sessionId, gateway);
            if (verified) break;
          } catch (e) {
            // Not paid yet, wait and retry
          }
          await Future.delayed(const Duration(seconds: 3));
        }
        
        await app.checkAuth(); // Refresh user data
        
        Navigator.pop(context); // Close loader
        
        if (verified) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(app.t('Payment Successful'))),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(app.t('Payment verification timed out. If you paid, it will reflect shortly.')), backgroundColor: Colors.orange),
            );
          }
        }
      } else {
        Navigator.pop(context); // Close loader
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop(); // Close loader safely
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(\"\${app.t('Error')}: \$e\"), backgroundColor: Colors.red),
        );
      }
    }
  }";

$idx = -1;
foreach ($lines as $i => $line) {
    if (strpos($line, "  Future<void> _initiateCheckout(int planId, String gateway, AppState app) async {") !== false) {
        $idx = $i;
        break;
    }
}

if ($idx !== -1) {
    $endIdx = -1;
    for ($i = $idx + 1; $i < count($lines); $i++) {
        if (strpos($lines[$i], "  @override") !== false && strpos($lines[$i+1], "  Widget build(BuildContext context) {") !== false) {
            $endIdx = $i;
            break;
        }
    }
    
    if ($endIdx !== -1) {
        array_splice($lines, $idx, $endIdx - $idx, explode("\n", $insertText));
        file_put_contents($filePath, implode("\n", $lines));
        echo "Fixed successfully!\n";
    } else {
        echo "End pattern not found.\n";
    }
} else {
    echo "Start pattern not found.\n";
}
