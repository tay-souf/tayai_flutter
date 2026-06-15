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
      
      Navigator.pop(context); // Close loader
      
      if (sessionId != null) {
        // Show dialog asking user to confirm they paid
        bool? verified = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E24),
            title: Text(app.t('Complete Payment'), style: const TextStyle(color: Colors.white)),
            content: Text(app.t('Please complete the payment in the browser window that just opened. Click below when you are done.'), style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(app.t('Cancel'), style: const TextStyle(color: Colors.white54)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(app.t('I have paid')),
              ),
            ],
          ),
        );
        
        if (verified == true) {
          showDialog(
            context: context, 
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator())
          );
          
          await _paymentService.verifySession(sessionId, gateway);
          
          await app.checkAuth();
          
          Navigator.pop(context); // Close loader
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(app.t('Payment Successful'))),
            );
          }
        }
      }
    } catch (e) {
      // We might have a loader open, try to pop it safely if it's there
      // Navigator.canPop might not be 100% reliable for dialogs if it's the root, but it's okay.
      Navigator.of(context, rootNavigator: true).pop();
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
