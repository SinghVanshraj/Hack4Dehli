import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/data_base_service.dart';
import 'package:hack4delhi/features/auth/viewmodels/auth_view_model.dart';
import 'package:hack4delhi/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:hack4delhi/features/recommendations/viewmodels/ai_view_model.dart';
import 'package:provider/provider.dart';

class RecommendationsView extends StatefulWidget {
  const RecommendationsView({super.key});

  @override
  State<RecommendationsView> createState() => _RecommendationsViewState();
}

class _RecommendationsViewState extends State<RecommendationsView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _dbService = DatabaseService();
  
  String? _userName;
  String? _userAge;
  String? _userCategory;
  bool _hasLoadedInitial = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authVM = context.read<AuthViewModel>();
    if (authVM.user != null) {
      final userDetail = await _dbService.getUserDetail(authVM.user!.uid);
      if (userDetail != null && mounted) {
        setState(() {
          _userName = userDetail.username;
          _userAge = userDetail.age;
          _userCategory = userDetail.category;
        });
        
        // Auto-generate initial recommendation after user data is loaded
        if (!_hasLoadedInitial) {
          _hasLoadedInitial = true;
          _generateInitialRecommendation();
        }
      }
    }
  }

  void _generateInitialRecommendation() {
    final dashboardVM = context.read<DashboardViewModel>();
    final aiVM = context.read<GeminiAIViewModel>();
    
    if (dashboardVM.aqi != null && aiVM.messages.isEmpty) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          aiVM.getAIRecommendations(
            aqiData: dashboardVM.aqi!,
            location: "Delhi",
            userName: _userName,
            userAge: _userAge,
            userCategory: _userCategory,
          );
        }
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final aiVM = context.read<GeminiAIViewModel>();
    final dashboardVM = context.read<DashboardViewModel>();

    aiVM.addUserMessage(text);
    _messageController.clear();

    if (dashboardVM.aqi != null) {
      aiVM.getAIRecommendations(
        aqiData: dashboardVM.aqi!,
        location: "Delhi",
        userMessage: text,
        userName: _userName,
        userAge: _userAge,
        userCategory: _userCategory,
      );
    }

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients && mounted) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final aiVM = context.watch<GeminiAIViewModel>();
    final dashboardVM = context.watch<DashboardViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Recommendations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (dashboardVM.aqi != null) {
                aiVM.clearMessages();
                aiVM.getAIRecommendations(
                  aqiData: dashboardVM.aqi!,
                  location: "Delhi",
                  userName: _userName,
                  userAge: _userAge,
                  userCategory: _userCategory,
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // AQI Summary Card
          if (dashboardVM.aqi != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getAqiColor(dashboardVM.aqi!.aqi).withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: _getAqiColor(dashboardVM.aqi!.aqi),
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Current AQI: ',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '${dashboardVM.aqi!.aqi}',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _getAqiColor(dashboardVM.aqi!.aqi),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getAqiColor(dashboardVM.aqi!.aqi),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getAqiLabel(dashboardVM.aqi!.aqi),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_userName != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '👤 $_userName • $_userAge years • $_userCategory',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          
          // Messages List
          Expanded(
            child: aiVM.messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                        SizedBox(height: 20),
                        Text(
                          '🤖 AI is analyzing air quality...',
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Generating personalized recommendations',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: aiVM.messages.length,
                    itemBuilder: (context, index) {
                      final message = aiVM.messages[index];
                      final isUser = message['role'] == 'user';
                      
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.85,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? Colors.blue[600]
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isUser)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Icon(Icons.smart_toy, size: 16, color: Colors.blue),
                                      SizedBox(width: 6),
                                      Text(
                                        'AI Assistant',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Text(
                                message['message']!,
                                style: TextStyle(
                                  color: isUser ? Colors.white : Colors.black87,
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          // Loading Indicator
          if (aiVM.isLoading)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border(top: BorderSide(color: Colors.blue[200]!)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text(
                    '🤖 AI is thinking...',
                    style: TextStyle(color: Colors.blue),
                  ),
                ],
              ),
            ),
          
          // Input Field
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Ask about air quality...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(color: Colors.blue, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded),
                      color: Colors.white,
                      iconSize: 24,
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAqiColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow[700]!;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.brown[800]!;
  }

  String _getAqiLabel(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy';
    if (aqi <= 200) return 'Very Unhealthy';
    if (aqi <= 300) return 'Hazardous';
    return 'Severe';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}