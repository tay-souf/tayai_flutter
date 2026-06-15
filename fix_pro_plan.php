<?php
$filePath = "lib/screens/pro/pro_screen.dart";
$content = file_get_contents($filePath);

$helpers = "  String _getButtonLabel(dynamic selectedPlan, AppState app) {
    if (app.user == null || app.user!['current_plan'] == null) {
      if (selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0) {
        return app.t('Start \${selectedPlan['trial_days']}-Day Free Trial');
      }
      return app.t('Subscribe');
    }

    final currentPlanId = app.user!['current_plan']['id'];
    if (selectedPlan['id'] == currentPlanId) {
      return app.t('Current Plan');
    }

    double currentPrice = 0;
    try {
      final cp = _plans.firstWhere((p) => p['id'] == currentPlanId);
      currentPrice = double.parse(cp['monthly_price'].toString());
    } catch (e) {}

    double selectedPrice = 0;
    try {
      selectedPrice = double.parse(selectedPlan['monthly_price'].toString());
    } catch (e) {}

    if (selectedPrice > currentPrice) {
      return app.t('Upgrade');
    } else {
      return app.t('Downgrade');
    }
  }

  bool _isCurrentPlan(dynamic selectedPlan, AppState app) {
    if (app.user == null || app.user!['current_plan'] == null) return false;
    return selectedPlan['id'] == app.user!['current_plan']['id'];
  }

  @override";

$content = str_replace("  @override\n  Widget build(BuildContext context)", $helpers . "\n  Widget build(BuildContext context)", $content);

$buttonSearch = "                    child: ElevatedButton(
                      onPressed: () => _handleSubscribe(selectedPlan, app),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE5E5E5),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0
                            ? app.t('Start \${selectedPlan['trial_days']}-Day Free Trial')
                            : app.t('Subscribe'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),";

$buttonReplace = "                    child: ElevatedButton(
                      onPressed: _isCurrentPlan(selectedPlan, app) ? null : () => _handleSubscribe(selectedPlan, app),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isCurrentPlan(selectedPlan, app) ? const Color(0xFF333333) : const Color(0xFFE5E5E5),
                        foregroundColor: _isCurrentPlan(selectedPlan, app) ? Colors.white54 : Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        _getButtonLabel(selectedPlan, app),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),";

$content = str_replace($buttonSearch, $buttonReplace, $content);

file_put_contents($filePath, $content);
echo "Fixed successfully!\n";
