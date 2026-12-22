with open('lib/screens/race/race_weekend_screen.dart', 'r') as f:
    lines = f.readlines()

# Replace lines 26-60 (indices 25-59)
new_lines = lines[:25] + [
    '  @override\n',
    '  Widget build(BuildContext context, WidgetRef ref) {\n',
    '    final latestSessionAsync = ref.watch(latestSessionProvider);\n',
    '\n',
    '    return Scaffold(\n',
    '      backgroundColor: AppColors.backgroundPrimary,\n',
    '      body: SafeArea(\n',
    '        child: Column(\n',
    '          children: [\n',
    '            // Offline banner\n',
    '            const OfflineBanner(),\n',
    '            // Content\n',
    '            Expanded(\n',
    '              child: latestSessionAsync.when(\n',
    '                data: (session) {\n',
    '                  if (session == null) {\n',
    '                    return _buildNoSession();\n',
    '                  }\n',
    '                  // If the session hasn\'t started yet, show an upcoming screen\n',
    '                  if (session.isUpcoming) {\n',
    '                    return _buildUpcomingSession(ref, session);\n',
    '                  }\n',
    '                  return _buildSessionContent(ref, session);\n',
    '                },\n',
    '                loading: () => const Center(\n',
    '                  child: CircularProgressIndicator(color: AppColors.f1Red),\n',
    '                ),\n',
    '                error: (e, _) => _buildError(\n',
    '                  e.toString(),\n',
    '                  () => ref.refresh(latestSessionProvider),\n',
    '                ),\n',
    '              ),\n',
    '            ),\n',
    '          ],\n',
    '        ),\n',
    '      ),\n',
    '    );\n',
    '  }\n',
    '\n',
] + lines[60:]

with open('lib/screens/race/race_weekend_screen.dart', 'w') as f:
    f.writelines(new_lines)

print('Fixed!')