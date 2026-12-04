import 'package:flutter/material.dart';

void main() => runApp(const AuraApp());

const ink = Color(0xFF101114);
const panel = Color(0xFF1A1C21);
const accent = Color(0xFF9B8CFF);

class AuraApp extends StatelessWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aura',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          surface: panel,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;
  final pages = const [ChatPage(), DashboardPage(), AccountPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: accent.withValues(alpha: .18),
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final messages = <String>[];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add(text);
      controller.clear();
    });
    // TODO: Connect this composer to the selected AI provider/backend.
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              const Text('Aura', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
              const Spacer(),
              IconButton(
                tooltip: 'Recent chats',
                onPressed: () => showModalBottomSheet(
                  context: context,
                  backgroundColor: panel,
                  builder: (_) => const RecentChatsSheet(),
                ),
                icon: const Icon(Icons.history_rounded),
              ),
              IconButton(
                tooltip: 'New chat',
                onPressed: () => setState(messages.clear),
                icon: const Icon(Icons.add_comment_outlined),
              ),
            ],
          ),
        ),
        Expanded(
          child: messages.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 38, color: accent),
                      SizedBox(height: 18),
                      Text('What can I help with?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Text('Ask anything. Start a conversation.', style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(18),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      constraints: const BoxConstraints(maxWidth: 320),
                      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)),
                      child: Text(messages[i]),
                    ),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Container(
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white10)),
            child: Row(
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.add, color: Colors.white70)),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => send(),
                    decoration: const InputDecoration(
                      hintText: 'Message Aura...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(onPressed: send, icon: const Icon(Icons.arrow_upward_rounded, color: accent)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text('Your workspace', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 24),
        const _SectionTitle('Workspace'),
        _DashboardTile(
          icon: Icons.extension_outlined,
          title: 'Plugins & skills',
          subtitle: 'Connect services and manage AI skills',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PluginsPage())),
        ),
        _DashboardTile(
          icon: Icons.person_outline,
          title: 'My account',
          subtitle: 'Profile and preferences',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountPage())),
        ),
        _DashboardTile(
          icon: Icons.history_rounded,
          title: 'Recent chats',
          subtitle: 'Continue a previous conversation',
          onTap: () => showModalBottomSheet(context: context, backgroundColor: panel, builder: (_) => const RecentChatsSheet()),
        ),
        const SizedBox(height: 24),
        const _SectionTitle('Calling'),
        _DashboardTile(
          icon: Icons.call_outlined,
          title: 'Instant call',
          subtitle: 'Number-free calling is coming soon',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CallingPage())),
        ),
      ],
    );
  }
}

class PluginsPage extends StatelessWidget {
  const PluginsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plugins & skills'), backgroundColor: ink),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _SectionTitle('Plugins'),
          const _DashboardTile(icon: Icons.code, title: 'GitHub', subtitle: 'Connect repositories and manage code'),
          const _DashboardTile(icon: Icons.mail_outline, title: 'Gmail', subtitle: 'Connect your inbox and manage email'),
          const SizedBox(height: 24),
          const _SectionTitle('Skills'),
          const _DashboardTile(icon: Icons.wb_twilight_outlined, title: 'Morning', subtitle: 'A personal morning briefing'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => showDialog(context: context, builder: (_) => const AlertDialog(
              title: Text('Create a skill'),
              content: Text('Custom JSON skills will be available in a future build.'),
            )),
            icon: const Icon(Icons.add),
            label: const Text('Make new skill'),
          ),
          const SizedBox(height: 8),
          const Text('Creating new plugins is currently unavailable.', style: TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My account'), backgroundColor: ink),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          CircleAvatar(radius: 34, backgroundColor: panel, child: Icon(Icons.person, size: 34)),
          SizedBox(height: 14),
          Center(child: Text('Your account', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
          SizedBox(height: 6),
          Center(child: Text('Sign-in and profile settings will appear here.', style: TextStyle(color: Colors.white54))),
        ],
      ),
    );
  }
}

class CallingPage extends StatelessWidget {
  const CallingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Instant call'), backgroundColor: ink),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.call, size: 52, color: accent),
              const SizedBox(height: 18),
              const Text('Number-free calling', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              const Text('Find and call friends using private app identities. Calls will require clear consent from both people.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
              const SizedBox(height: 24),
              FilledButton(onPressed: null, child: const Text('Calling service not connected yet')),
            ],
          ),
        ),
      ),
    );
  }
}

class RecentChatsSheet extends StatelessWidget {
  const RecentChatsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Recent chats', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            SizedBox(height: 16),
            Text('Your conversations will show up here.', style: TextStyle(color: Colors.white54)),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 1.5, color: Colors.white38, fontWeight: FontWeight.w700)),
  );
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _DashboardTile({required this.icon, required this.title, required this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(13)),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      ),
    );
  }
}
