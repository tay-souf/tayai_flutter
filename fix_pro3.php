<?php
$filePath = "lib/screens/pro/pro_screen.dart";
$content = file_get_contents($filePath);
$lines = explode("\n", $content);

$insertText = "  Future<void> _fetchPlans() async {
    try {
      final baseUrl = kIsWeb ? ApiConstants.apiUrl : ApiConstants.apiUrl;
      final response = await http.get(Uri.parse('\$baseUrl/plans'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          if (!mounted) return;
          setState(() {
            _plans = data['plans'];
            if (data['gateways'] != null) {
              _gateways = List<String>.from(data['gateways']);
            }
            _isLoading = false;
          });
        }
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _handleSubscribe(dynamic plan, AppState app) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131315), // Very dark, elegant background";

$idx = -1;
foreach ($lines as $i => $line) {
    if (strpos($line, "      backgroundColor: const Color(0xFF131315), // Very dark, elegant background") !== false) {
        $idx = $i;
        break;
    }
}

if ($idx !== -1) {
    array_splice($lines, $idx, 1, explode("\n", $insertText));
    file_put_contents($filePath, implode("\n", $lines));
    echo "Fixed successfully!\n";
} else {
    echo "Start pattern not found.\n";
}
