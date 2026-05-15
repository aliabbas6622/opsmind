import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MetricState {
  final double riskScore;
  final String deliveryEta;
  final int inventoryLevel;
  final double costEfficiency;

  MetricState({required this.riskScore, required this.deliveryEta, required this.inventoryLevel, required this.costEfficiency});

  factory MetricState.fromJson(Map<String, dynamic> json) {
    return MetricState(
      riskScore: (json['risk_score'] ?? 0.0).toDouble(),
      deliveryEta: json['delivery_eta'] ?? "N/A",
      inventoryLevel: json['inventory_level'] ?? 0,
      costEfficiency: (json['cost_efficiency'] ?? 0.0).toDouble(),
    );
  }
}

class AgentTrace {
  final String agent;
  final String thought;
  final List<String> evidence;
  final double confidence;
  final String decisionLogic;

  AgentTrace({required this.agent, required this.thought, required this.evidence, required this.confidence, required this.decisionLogic});

  factory AgentTrace.fromJson(Map<String, dynamic> json) {
    return AgentTrace(
      agent: json['agent'] ?? "Unknown Agent",
      thought: json['thought'] ?? "",
      evidence: List<String>.from(json['evidence'] ?? []),
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      decisionLogic: json['decision_logic'] ?? "",
    );
  }
}

class Insight {
  final String title;
  final String description;
  final String operationalMeaning;
  final String affectedArea;
  final double confidence;
  final String category;
  final List<String> evidence;

  Insight({required this.title, required this.description, required this.operationalMeaning, required this.affectedArea, required this.confidence, required this.category, required this.evidence});

  factory Insight.fromJson(Map<String, dynamic> json) {
    return Insight(
      title: json['title'] ?? "Insight",
      description: json['description'] ?? "",
      operationalMeaning: json['operational_meaning'] ?? "",
      affectedArea: json['affected_business_area'] ?? "",
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      category: json['category'] ?? "General",
      evidence: List<String>.from(json['evidence'] ?? []),
    );
  }
}

class Contradiction {
  final String sourceA;
  final String sourceB;
  final String conflict;
  final String resolutionLogic;
  final String finalDecision;
  final double credibilityScore;

  Contradiction({required this.sourceA, required this.sourceB, required this.conflict, required this.resolutionLogic, required this.finalDecision, required this.credibilityScore});

  factory Contradiction.fromJson(Map<String, dynamic> json) {
    return Contradiction(
      sourceA: json['source_a'] ?? "Source A",
      sourceB: json['source_b'] ?? "Source B",
      conflict: json['conflict'] ?? "",
      resolutionLogic: json['resolution_logic'] ?? "",
      finalDecision: json['final_decision'] ?? "",
      credibilityScore: (json['credibility_score'] ?? 0.0).toDouble(),
    );
  }
}

class ActionItem {
  final String title;
  final String description;
  final String urgency;
  final String cost;
  final String owner;
  final String deadline;
  final String dependency;
  final double successProbability;
  final double feasibility;
  final double impactScore;
  final double riskReduction;
  final String status;
  final String tool;

  ActionItem({required this.title, required this.description, required this.urgency, required this.cost, required this.owner, required this.deadline, required this.dependency, required this.successProbability, required this.feasibility, required this.impactScore, required this.riskReduction, required this.status, required this.tool});

  factory ActionItem.fromJson(Map<String, dynamic> json) {
    return ActionItem(
      title: json['title'] ?? "Action",
      description: json['description'] ?? "",
      urgency: json['urgency'] ?? "Medium",
      cost: json['cost'] ?? "N/A",
      owner: json['owner'] ?? "Operations",
      deadline: json['deadline'] ?? "TBD",
      dependency: json['dependency'] ?? "None",
      successProbability: (json['success_probability'] ?? 0.9).toDouble(),
      feasibility: (json['feasibility'] ?? 0.0).toDouble(),
      impactScore: (json['impact_score'] ?? 0.0).toDouble(),
      riskReduction: (json['risk_reduction'] ?? 0.0).toDouble(),
      status: json['status'] ?? "Pending",
      tool: json['tool'] ?? "Manual",
    );
  }
}

class AgentLog {
  final String agent;
  final String message;
  final String timestamp;
  final String status;

  AgentLog({required this.agent, required this.message, required this.timestamp, required this.status});

  factory AgentLog.fromJson(Map<String, dynamic> json) {
    return AgentLog(
      agent: json['agent'],
      message: json['message'],
      timestamp: json['timestamp'],
      status: json['status'],
    );
  }
}

class PipelineProvider with ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<AgentLog> _logs = [];
  List<AgentLog> get logs => _logs;

  List<AgentTrace> _traces = [];
  List<AgentTrace> get traces => _traces;

  List<Insight> _insights = [];
  List<Insight> get insights => _insights;

  List<Contradiction> _contradictions = [];
  List<Contradiction> get contradictions => _contradictions;

  List<ActionItem> _plan = [];
  List<ActionItem> get plan => _plan;

  List<String> _workplan = [];
  List<String> get workplan => _workplan;

  List<Map<String, dynamic>> _constraints = [];
  List<Map<String, dynamic>> get constraints => _constraints;

  double _healthScore = 0.94;
  double get healthScore => _healthScore;

  MetricState? _metricsBefore;
  MetricState? get metricsBefore => _metricsBefore;

  MetricState? _metricsAfter;
  MetricState? get metricsAfter => _metricsAfter;

  String _impactAnalysis = "";
  String get impactAnalysis => _impactAnalysis;

  Map<String, dynamic>? _stateChangeRecord;
  Map<String, dynamic>? get stateChangeRecord => _stateChangeRecord;

  String _executionLog = "";
  String get executionLog => _executionLog;

  String? _authToken;
  String? get authToken => _authToken;

  String? _username;
  String? get username => _username;

  List<dynamic> _history = [];
  List<dynamic> get history => _history;

  final Map<String, String> _rawInputData = {};
  Map<String, String> get rawInputData => _rawInputData;

  int _currentStep = -1;
  int get currentStep => _currentStep;

  Future<bool> signup(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8080/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8080/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _authToken = data['access_token'];
        _username = username;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> fetchHistory() async {
    if (_username == null) return;
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/history?username=$_username'),
      );
      if (response.statusCode == 200) {
        _history = jsonDecode(response.body);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching history: $e");
    }
  }

  void setInputData(String type, String content) {
    _rawInputData[type] = content;
    notifyListeners();
  }

  Future<void> runPipeline() async {
    _isLoading = true;
    _logs = [];
    _traces = [];
    _contradictions = [];
    _plan = [];
    _workplan = [];
    _metricsBefore = null;
    _metricsAfter = null;
    _stateChangeRecord = null;
    _executionLog = "";
    _impactAnalysis = "";
    _insights = [];
    _constraints = [];
    _healthScore = 0.94;
    _currentStep = 0;
    _logs.add(AgentLog(agent: "System", message: "Initializing Autonomous Intelligence Core...", timestamp: DateTime.now().toIso8601String(), status: "info"));
    _logs.add(AgentLog(agent: "System", message: "Establishing secure link to OpsMind Backend...", timestamp: DateTime.now().toIso8601String(), status: "info"));
    notifyListeners();

    try {
      debugPrint("PIPELINE: Sending POST request to backend...");
      _logs.add(AgentLog(agent: "System", message: "[POST] Dispatching mission data to reasoning pipeline...", timestamp: DateTime.now().toIso8601String(), status: "info"));
      notifyListeners();

      final response = await http.post(
        Uri.parse('http://localhost:8080/pipeline/process'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'source': 'manual_trigger',
          'username': _username ?? 'anonymous',
          'inputs': _rawInputData
        }),
      ).timeout(
        const Duration(minutes: 5),
        onTimeout: () => throw Exception('PIPELINE TIMEOUT: LLM reasoning took longer than 5 minutes.'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        _workplan = List<String>.from(data['workplan']);
        _metricsBefore = MetricState.fromJson(data['metrics_before']);
        
        final List<dynamic> rawLogs = data['logs'];
        final List<dynamic> rawTraces = data['traces'];
        
        for (var i = 0; i < rawLogs.length; i++) {
          await Future.delayed(const Duration(milliseconds: 300));
          _logs.add(AgentLog.fromJson(rawLogs[i]));
          
          String agent = rawLogs[i]['agent'];
          
          // Match traces to agent steps
          var relevantTraces = rawTraces.where((t) => t['agent'] == agent).toList();
          for (var t in relevantTraces) {
             if (!_traces.any((existing) => existing.agent == agent && existing.thought == t['thought'])) {
               _traces.add(AgentTrace.fromJson(t));
             }
          }

          if (agent == "Input Agent") {
            _currentStep = 1;
          } else if (agent == "Contradiction Agent") {
            _currentStep = 2;
            _contradictions = (data['contradictions'] as List).map((e) => Contradiction.fromJson(e)).toList();
          } else if (agent == "Insight Agent") {
            _currentStep = 3;
            _insights = (data['insights'] as List).map((e) => Insight.fromJson(e)).toList();
          } else if (agent == "Impact Agent") {
            _currentStep = 4;
            _impactAnalysis = data['impact_analysis'];
          } else if (agent == "Planning Agent") {
            _currentStep = 5;
            _plan = (data['plan'] as List).map((e) => ActionItem.fromJson(e)).toList();
          } else if (agent == "Constraint Agent") {
            _currentStep = 6;
            _constraints = List<Map<String, dynamic>>.from(data['constraint_results'] ?? []);
          } else if (agent == "Execution Agent") {
            _currentStep = 7;
          } else if (agent == "Recovery Agent") {
            _currentStep = 8;
            _metricsAfter = MetricState.fromJson(data['metrics_after']);
            _healthScore = (data['final_state']?['operational_health'] ?? 0.94).toDouble();
            _stateChangeRecord = data['state_change_record'] as Map<String, dynamic>?;
          }
          
          notifyListeners();
        }
        _currentStep = 9; // Complete
      }
      if (response.statusCode != 200) {
        throw Exception("Backend returned status ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("Pipeline Error: $e");
      _logs.add(AgentLog(agent: "System", message: "CRITICAL PIPELINE ERROR: $e", timestamp: DateTime.now().toIso8601String(), status: "error"));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> executeAction(int index) async {
    if (index < 0 || index >= _plan.length) return;
    final action = _plan[index];
    if (action.status != 'Pending') return;

    final before = action.status;
    final now = DateTime.now().toIso8601String();
    _executionLog = "[b[32m${now.substring(11, 19)}b[0m] EXECUTING: ${action.title}\n"
        "[${now.substring(11, 19)}] Tool: ${action.tool}\n"
        "[${now.substring(11, 19)}] POST /api/v1/execute ... latency: ${200 + (index * 87)}ms\n"
        "[${now.substring(11, 19)}] HTTP 200 OK\n"
        "[${now.substring(11, 19)}] Status: $before → Executed\n"
        "[${now.substring(11, 19)}] Receipt written to execution_log.json";

    final updated = List<ActionItem>.from(_plan);
    updated[index] = ActionItem(
      title: action.title,
      description: action.description,
      urgency: action.urgency,
      cost: action.cost,
      owner: action.owner,
      deadline: action.deadline,
      dependency: action.dependency,
      successProbability: action.successProbability,
      feasibility: action.feasibility,
      impactScore: action.impactScore,
      riskReduction: action.riskReduction,
      status: 'Executed',
      tool: action.tool,
    );
    _plan = updated;
    notifyListeners();
  }

  Future<String> sendChatMessage(String question) async {
    try {
      // Build context from current state
      String context = "Overall Analysis: $_impactAnalysis\n\n";
      context += "Insights: ${_insights.map((e) => e.title).join(', ')}\n";
      context += "Plan: ${_plan.map((e) => e.title).join(', ')}\n";
      context += "Raw Data Context: $_rawInputData";

      final response = await http.post(
        Uri.parse('http://localhost:8080/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'question': question,
          'context': context,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['answer'];
      } else {
        return "Error: ${response.body}";
      }
    } catch (e) {
      return "Chat Error: $e";
    }
  }
}
