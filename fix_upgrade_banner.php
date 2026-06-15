<?php
// 1. Update sidebar.dart
$sidebarPath = "lib/widgets/layout/sidebar.dart";
$sidebarContent = file_get_contents($sidebarPath);
$sidebarSearch = "          // Upgrade Plan Block
          if (app.isLoggedIn)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _UpgradePlanBlock(";
$sidebarReplace = "          // Upgrade Plan Block
          if (app.isLoggedIn && !app.isHighestPlan)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _UpgradePlanBlock(";
$sidebarContent = str_replace($sidebarSearch, $sidebarReplace, $sidebarContent);
file_put_contents($sidebarPath, $sidebarContent);

// 2. Update chat_screen.dart
$chatPath = "lib/screens/chat/chat_screen.dart";
$chatContent = file_get_contents($chatPath);
$chatSearch = "          if (app.isLoggedIn) ...[
            Wrap(
              children: [
                _SuggestionChip(
                  text: 'Upgrade Plan',";
$chatReplace = "          if (app.isLoggedIn && !app.isHighestPlan) ...[
            Wrap(
              children: [
                _SuggestionChip(
                  text: 'Upgrade Plan',";
$chatContent = str_replace($chatSearch, $chatReplace, $chatContent);
file_put_contents($chatPath, $chatContent);

echo "Upgrade banners hidden for highest plan!\n";
