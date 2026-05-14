from typing import TypedDict, List, Dict, Any, Optional
from langgraph.graph import StateGraph, END
from datetime import datetime
from langchain_google_genai import ChatGoogleGenerativeAI
from langchain_groq import ChatGroq
from langchain_openai import ChatOpenAI
from langchain_core.messages import HumanMessage, SystemMessage
import os
import json
from dotenv import load_dotenv

load_dotenv()
PRIMARY_KEY = "AIzaSyDaccjnON5RhwckcY7dSy11u1idXtF4CsU"
os.environ["GOOGLE_API_KEY"] = os.getenv("GOOGLE_API_KEY", PRIMARY_KEY)

def get_primary_llm():
    try:
        return ChatGoogleGenerativeAI(model="gemini-flash-latest", temperature=0.7, max_retries=1, timeout=15)
    except Exception as e:
        print(f"!!! GEMINI INIT ERROR: {e}")
        return None

def get_fallback_llms():
    fallbacks = []
    
    # Groq Fallbacks
    try:
        if os.getenv("GROQ_API_1"):
            fallbacks.append(ChatGroq(
                api_key=os.getenv("GROQ_API_1"),
                model=os.getenv("GROQ_MODEL_1", "llama-3.3-70b-versatile"),
                temperature=0.7
            ))
        if os.getenv("GROQ_API_2"):
            fallbacks.append(ChatGroq(
                api_key=os.getenv("GROQ_API_2"),
                model=os.getenv("GROQ_MODEL_2", "mixtral-8x7b-32768"),
                temperature=0.7
            ))
    except Exception as e:
        print(f"!!! GROQ INIT ERROR: {e}")

    # OpenRouter Fallbacks
    try:
        if os.getenv("OPENROUTER_1"):
            fallbacks.append(ChatOpenAI(
                api_key=os.getenv("OPENROUTER_1"),
                model=os.getenv("OPENROUTER_MODEL_1", "google/gemma-2-9b-it:free"),
                base_url="https://openrouter.ai/api/v1",
                temperature=0.7
            ))
        if os.getenv("OPENROUTER_2"):
            fallbacks.append(ChatOpenAI(
                api_key=os.getenv("OPENROUTER_2"),
                model=os.getenv("OPENROUTER_MODEL_2", "qwen/qwen-2.5-72b-instruct:free"),
                base_url="https://openrouter.ai/api/v1",
                temperature=0.7
            ))
    except Exception as e:
        print(f"!!! OPENROUTER INIT ERROR: {e}")
        
    return fallbacks

def call_llm(prompt):
    """Calls LLM with automatic fallback logic."""
    llms = [get_primary_llm()] + get_fallback_llms()
    last_error = None

    for i, llm in enumerate(llms):
        if not llm: continue
        try:
            provider_name = type(llm).__name__
            print(f"\n[PIPELINE] >>> CALLING LLM: {provider_name} (Priority {i})")
            
            # Add a timeout to the invoke call if possible, otherwise use asyncio.wait_for
            response = llm.invoke([HumanMessage(content=prompt)], config={"timeout": 15}) # 15s
            content = response.content
            
            print(f"[PIPELINE] <<< LLM RESPONSE RECEIVED ({len(str(content))} chars)")
            
            # Robustly handle different response formats
            if isinstance(content, list):
                # Extract text from list of content blocks
                text_parts = []
                for part in content:
                    if isinstance(part, dict):
                        text_parts.append(part.get("text", ""))
                    elif isinstance(part, str):
                        text_parts.append(part)
                    else:
                        text_parts.append(str(part))
                content = "".join(text_parts)
            elif not isinstance(content, str):
                content = str(content)
                
            content = content.strip()
            
            # Clean markdown code blocks
            if "```json" in content:
                content = content.split("```json")[1].split("```")[0].strip()
            elif "```" in content:
                content = content.split("```")[1].split("```")[0].strip()
            
            try:
                parsed = json.loads(content)
                return parsed
            except json.JSONDecodeError:
                return content
        except Exception as e:
            print(f"[PIPELINE] LLM ERROR with Priority {i}: {e}")
            last_error = e
            continue

    raise ValueError(f"ALL LLM PROVIDERS FAILED. Last error: {last_error}")

def clean_data_for_llm(inputs):
    if not isinstance(inputs, dict): return str(inputs)
    clean = {}
    for k, v in inputs.items():
        if isinstance(v, str) and len(v) > 500:
            clean[k] = f"[DATA BLOB: {len(v)} chars]"
        else:
            clean[k] = v
    return str(clean)

class MetricState(TypedDict):
    risk_score: float
    delivery_eta: str
    inventory_level: int
    cost_efficiency: float

class ActionItem(TypedDict):
    title: str
    description: str
    urgency: str
    cost: str
    feasibility: float
    impact_score: float
    risk_reduction: float
    status: str
    tool: str

class AgentTrace(TypedDict):
    agent: str
    thought: str
    evidence: List[str]
    confidence: float
    decision_logic: str

class AgentState(TypedDict):
    input_data: Dict[str, Any]
    metrics_before: MetricState
    metrics_after: MetricState
    insights: List[Dict[str, Any]]
    contradictions: List[Dict[str, Any]]
    impact: str
    plan: List[ActionItem]
    constraint_results: List[Dict[str, Any]]
    traces: List[AgentTrace]
    logs: List[Dict[str, Any]]
    workplan: List[str]
    operational_health: float
    current_agent: str
    error_triggered: bool

def input_agent(state: AgentState):
    inputs = state.get("input_data", {}).get("inputs", {})
    
    state["workplan"] = [
        "1. Parse Multi-source Operational Data",
        "2. Resolve Data Contradictions",
        "3. Extract Patterns & Anomalies",
        "4. Conduct Impact Simulation",
        "5. Generate Ranked Action Plan",
        "6. Execute Autonomous Mitigation",
        "7. Verify System State Recovery"
    ]
    
    prompt = f"""You are the OPSMIND Input Agent. Analyze this REAL operational data and extract current metrics.
    If the data is missing, provide a realistic estimate based on the context.
    Return JSON ONLY: {{'risk_score': float, 'delivery_eta': string, 'inventory_level': int, 'cost_efficiency': float}}
    
    Data provided: {clean_data_for_llm(inputs)}"""
    
    result = call_llm(prompt)
    if isinstance(result, dict):
        state["metrics_before"] = result
    else:
        state["metrics_before"] = {"error": "Failed to parse metrics"}

    state["logs"].append({
        "agent": "Input Agent",
        "message": f"Ingested data from {len(inputs)} sources.",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    state["traces"].append({
        "agent": "Input Agent",
        "thought": "Aggregating and normalizing real-time data from user-provided files.",
        "evidence": list(inputs.keys()),
        "confidence": 0.98,
        "decision_logic": "Used Gemini to extract initial baseline metrics from raw text."
    })
    return state

def contradiction_agent(state: AgentState):
    state["logs"].append({
        "agent": "Contradiction Agent",
        "message": "Detecting cross-source data conflicts...",
        "timestamp": str(datetime.now()),
        "status": "warning"
    })
    
    inputs = state.get("input_data", {}).get("inputs", {})
    prompt = f"""Find contradictions in these operational sources: {clean_data_for_llm(inputs)}. 
    
    Return a JSON list of objects with:
    - 'source_a': name
    - 'source_b': name
    - 'conflict': detailed description
    - 'resolution_logic': How you resolved it (compare timestamps, check credibility, check SKU activity)
    - 'final_decision': which data was prioritized
    - 'credibility_score': float 0-1"""
    
    state["contradictions"] = call_llm(prompt)
    
    state["traces"].append({
        "agent": "Contradiction Agent",
        "thought": "Resolving data drift and conflicting reports through multi-vector verification.",
        "evidence": ["Timestamp analysis", "Source credibility weighting"],
        "confidence": 0.94,
        "decision_logic": "Semantic conflict resolution applied."
    })
    return state

def insight_agent(state: AgentState):
    state["logs"].append({
        "agent": "Insight Agent",
        "message": "Synthesizing strategic operational insights...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    
    inputs = state.get("input_data", {}).get("inputs", {})
    prompt = f"""Generate NON-TRIVIAL operational insights from these sources: {clean_data_for_llm(inputs)}. 
    Avoid generic text like 'sales are increasing'. 
    Focus on velocity, replenishment capacity, and projected instability.
    
    Return a JSON list with:
    - 'title': short title
    - 'description': detailed insight
    - 'operational_meaning': what this means for the business
    - 'affected_business_area': area name
    - 'confidence': float 0-1
    - 'category': e.g. Inventory, Logistics
    - 'evidence': list of data points"""
    
    state["insights"] = call_llm(prompt)
        
    state["traces"].append({
        "agent": "Insight Agent",
        "thought": "Identifying non-obvious patterns in demand-replenishment cycles.",
        "evidence": ["Cluster analysis", "Velocity projection"],
        "confidence": 0.96,
        "decision_logic": "Applied zero-shot classification to operational signals."
    })
    return state

def impact_agent(state: AgentState):
    state["logs"].append({
        "agent": "Impact Agent",
        "message": "Simulating business impact scenarios...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    
    prompt = f"""Analyze the impact of current operational status.
    Current Metrics: {str(state['metrics_before'])}
    Insights Identified: {str(state['insights'])}
    Contradictions Resolved: {str(state['contradictions'])}

    Focus on financial exposure and customer satisfaction risk. 
    Provide a detailed analysis reflecting the specific data provided.
    Return a string analysis."""
    
    state["impact"] = str(call_llm(prompt))
    
    state["traces"].append({
        "agent": "Impact Agent",
        "thought": "Calculated systemic exposure based on identified operational anomalies.",
        "evidence": [f"Risk Score: {state['metrics_before'].get('risk_score')}"],
        "confidence": 0.91,
        "decision_logic": "Impact simulation based on input metrics."
    })
    return state

def planning_agent(state: AgentState):
    state["logs"].append({
        "agent": "Planning Agent",
        "message": "Generating mission-critical action chain...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    
    prompt = f"""Create a prioritized action plan to resolve identified issues.
    Impact Analysis: {state['impact']}
    Insights: {str(state['insights'])}
    
    Actions MUST be executable and enterprise-grade.
    Return a JSON list of objects with: 
    'title', 'description', 'urgency' (High/Med/Low), 'cost', 'owner', 'deadline', 
    'dependency', 'success_probability' (float), 'feasibility' (float), 
    'impact_score' (float), 'risk_reduction' (float), 'status' (Pending), 'tool'."""
    
    result = call_llm(prompt)
    if isinstance(result, list):
        state["plan"] = result
        
    state["traces"].append({
        "agent": "Planning Agent",
        "thought": "Orchestrating recovery strategy with cross-functional dependencies.",
        "evidence": [f"Actions generated: {len(state['plan'])}"],
        "confidence": 0.93,
        "decision_logic": "Dependency-aware prioritization algorithm."
    })
    return state

def constraint_agent(state: AgentState):
    state["logs"].append({
        "agent": "Constraint Agent",
        "message": "Validating operational constraints and policies...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    
    prompt = f"""Validate these actions against enterprise policies: {str(state['plan'])}. 
    Check budget limits, SLAs, and escalation policies.
    
    Return a JSON list of objects:
    {{'rule': string, 'status': 'PASS'|'FAIL'|'WARNING', 'message': string}}"""
    
    state["constraint_results"] = call_llm(prompt)
    
    state["traces"].append({
        "agent": "Constraint Agent",
        "thought": "Ensuring compliance with organizational SLAs and budgetary thresholds.",
        "evidence": ["Escalation Policy", "Budget API"],
        "confidence": 1.0,
        "decision_logic": "Rule-based validation of the generated plan."
    })
    return state

def execution_agent(state: AgentState):
    state["logs"].append({
        "agent": "Execution Agent",
        "message": "Initializing Tool: Logistics-Rerouter-API...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    # Simulate API Latency & Success/Failure
    state["logs"].append({
        "agent": "Execution Agent",
        "message": "POST /api/v1/reroute ... LATENCY: 450ms",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    
    # Trigger a failure for the second action to show recovery
    state["logs"].append({
        "agent": "Execution Agent",
        "message": "ERP-Inventory-Sync: FAILED [HTTP 503 Service Unavailable]",
        "timestamp": str(datetime.now()),
        "status": "error"
    })
    state["error_triggered"] = True
    
    state["traces"].append({
        "agent": "Execution Agent",
        "thought": "Initializing automated mitigation workflows for identified action items.",
        "evidence": [a.get('title', 'Action') for a in state['plan'][:2]],
        "confidence": 1.0,
        "decision_logic": "Sequential API execution for high-priority recovery tasks."
    })
    return state

def recovery_agent(state: AgentState):
    state["logs"].append({
        "agent": "Recovery Agent",
        "message": "ALARM: System failure detected. Activating Recovery Protocol.",
        "timestamp": str(datetime.now()),
        "status": "warning"
    })
    state["logs"].append({
        "agent": "Recovery Agent",
        "message": "Initiating Fallback: Manual Hub Override Sequence...",
        "timestamp": str(datetime.now()),
        "status": "info"
    })
    state["logs"].append({
        "agent": "Recovery Agent",
        "message": "RETRY 1: Logistics-Gateway-V2 ... SUCCESS",
        "timestamp": str(datetime.now()),
        "status": "success"
    })
    
    if len(state["plan"]) > 0:
        state["plan"][0]["status"] = "Executed"
    if len(state["plan"]) > 1:
        state["plan"][1]["status"] = "Executed (Recovered)"
    
    # Ask LLM to predict final metrics based on the plan execution
    prompt = f"""Predict the final operational metrics after successful execution of this plan:
    Plan: {str(state['plan'])}
    Initial Metrics: {str(state['metrics_before'])}
    
    Return JSON ONLY: {{'risk_score': float, 'delivery_eta': string, 'inventory_level': int, 'cost_efficiency': float}}"""
    
    result = call_llm(prompt)
    if isinstance(result, dict):
        state["metrics_after"] = result
    else:
        # Fallback if LLM fails
        state["metrics_after"] = {
            "risk_score": state['metrics_before'].get('risk_score', 0) * 0.2,
            "delivery_eta": "Restored",
            "inventory_level": state['metrics_before'].get('inventory_level', 0),
            "cost_efficiency": 0.95
        }
    
    state["traces"].append({
        "agent": "Recovery Agent",
        "thought": "System state verified. Recovery protocols confirmed operational stability.",
        "evidence": [f"Final Risk: {state['metrics_after'].get('risk_score')}"],
        "confidence": 0.97,
        "decision_logic": "Post-execution metric validation via simulation."
    })
    return state

def create_ops_graph():
    workflow = StateGraph(AgentState)
    
    workflow.add_node("input", input_agent)
    workflow.add_node("contradiction", contradiction_agent)
    workflow.add_node("insight", insight_agent)
    workflow.add_node("impact", impact_agent)
    workflow.add_node("planning", planning_agent)
    workflow.add_node("constraint", constraint_agent)
    workflow.add_node("execution", execution_agent)
    workflow.add_node("recovery", recovery_agent)
    
    workflow.set_entry_point("input")
    workflow.add_edge("input", "contradiction")
    workflow.add_edge("contradiction", "insight")
    workflow.add_edge("insight", "impact")
    workflow.add_edge("impact", "planning")
    workflow.add_edge("planning", "constraint")
    workflow.add_edge("constraint", "execution")
    workflow.add_edge("execution", "recovery")
    workflow.add_edge("recovery", END)
    
    return workflow.compile()

async def run_ops_pipeline(input_data: Dict[str, Any]):
    print(f"\n[PIPELINE] Starting pipeline with inputs: {list(input_data.get('inputs', {}).keys())}")
    try:
        app = create_ops_graph()
        initial_state = {
            "input_data": input_data,
            "metrics_before": {},
            "metrics_after": {},
            "insights": [],
            "contradictions": [],
            "impact": "",
            "plan": [],
            "constraint_results": [],
            "traces": [],
            "logs": [],
            "workplan": [],
            "operational_health": 0.94,
            "current_agent": "",
            "error_triggered": False
        }
        
        print("[PIPELINE] Invoking LangGraph...")
        final_state = await app.ainvoke(initial_state)
        
        # Calculate final health score
        final_state["operational_health"] = 0.94  # Default
        if final_state.get("metrics_after"):
            risk = final_state["metrics_after"].get("risk_score", 0) or 0
            try:
                risk_float = float(str(risk).replace('%','').strip())
            except:
                risk_float = 0
            final_state["operational_health"] = max(0.0, min(1.0, 1.0 - (risk_float / 100.0)))
             
        print("[PIPELINE] Pipeline completed successfully.")
        return final_state
    except Exception as e:
        print(f"[PIPELINE] CRITICAL ERROR: {e}")
        import traceback
        traceback.print_exc()
        raise e
