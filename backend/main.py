from fastapi import FastAPI, UploadFile, File, HTTPException, Depends, Request, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
import uvicorn
import json
import asyncio
from datetime import datetime
from graph import run_ops_pipeline, call_llm, create_ops_graph
from motor.motor_asyncio import AsyncIOMotorClient
# pyrefly: ignore [missing-import]
from passlib.context import CryptContext
from jose import JWTError, jwt
import os
from dotenv import load_dotenv

load_dotenv()

# Configuration
SECRET_KEY = os.getenv("SECRET_KEY", "opsmind_super_secret_key_123")
ALGORITHM = "HS256"
MONGO_URI = os.getenv("MONGODB_URI", "mongodb://localhost:27017")

client = AsyncIOMotorClient(MONGO_URI)
db = client.opsmind_db
pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")

# In-Memory Fallbacks
IN_MEMORY_USERS = {}
IN_MEMORY_HISTORY = []

# Local Backup Configuration
BACKUP_DIR = "data"
if not os.path.exists(BACKUP_DIR):
    os.makedirs(BACKUP_DIR)

def local_backup(filename, data):
    filepath = os.path.join(BACKUP_DIR, filename)
    try:
        existing = []
        if os.path.exists(filepath):
            with open(filepath, 'r') as f:
                existing = json.load(f)
        existing.append(data)
        with open(filepath, 'w') as f:
            json.dump(existing, f, indent=4)
    except Exception as e:
        print(f"BACKUP ERROR: {e}")

app = FastAPI(title="OPSMIND CORE - Operational Intelligence")
print("\n" + "!"*60)
print("SYSTEM START: OPSMIND BACKEND ACTIVE ON PORT 8080")
print("!"*60 + "\n")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.middleware("http")
async def log_requests(request: Request, call_next):
    print(f"\n[DEBUG] Request: {request.method} {request.url}")
    try:
        response = await call_next(request)
        response.headers["Access-Control-Allow-Origin"] = "*"
        response.headers["Access-Control-Allow-Methods"] = "*"
        response.headers["Access-Control-Allow-Headers"] = "*"
        print(f"[DEBUG] Response Status: {response.status_code}")
        return response
    except Exception as e:
        print(f"[DEBUG] Request Failed: {e}")
        raise e

# Force CORS headers even on unhandled 500 errors
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    import traceback
    traceback.print_exc()
    return JSONResponse(
        status_code=500,
        content={"detail": str(exc)},
        headers={
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Methods": "*",
            "Access-Control-Allow-Headers": "*",
        }
    )

# Models
class User(BaseModel):
    username: str
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str

class MetricState(BaseModel):
    risk_score: float
    delivery_eta: str
    inventory_level: int
    cost_efficiency: float

class AgentLog(BaseModel):
    agent: str
    message: str
    timestamp: str
    status: str

class AgentTrace(BaseModel):
    agent: str
    thought: str
    evidence: List[str]
    confidence: float
    decision_logic: str

class Insight(BaseModel):
    title: str
    description: str
    operational_meaning: str
    affected_business_area: str
    confidence: float
    category: str
    evidence: List[str]

class Contradiction(BaseModel):
    source_a: str
    source_b: str
    conflict: str
    resolution_logic: str
    final_decision: str
    credibility_score: float

class ActionItem(BaseModel):
    title: str
    description: str
    urgency: str
    cost: str
    owner: str
    deadline: str
    dependency: str
    success_probability: float
    feasibility: float
    impact_score: float
    risk_reduction: float
    status: str
    tool: str

class PipelineResponse(BaseModel):
    session_id: str
    metrics_before: MetricState
    metrics_after: Optional[MetricState]
    insights: List[Insight]
    contradictions: List[Contradiction]
    impact_analysis: str
    plan: List[ActionItem]
    traces: List[AgentTrace]
    logs: List[AgentLog]
    workplan: List[str]
    constraint_results: List[Dict[str, Any]]
    final_state: Dict[str, Any]
    state_change_record: Optional[Dict[str, Any]] = None

# Auth Helpers
def get_password_hash(password):
    return pwd_context.hash(password)

def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def create_access_token(data: dict):
    return jwt.encode(data, SECRET_KEY, algorithm=ALGORITHM)

@app.post("/auth/signup")
async def signup(user: User):
    try:
        existing = await db.users.find_one({"username": user.username})
        if existing:
            raise HTTPException(status_code=400, detail="Username already registered")
    except Exception:
        if user.username in IN_MEMORY_USERS:
            raise HTTPException(status_code=400, detail="Username already registered")

    user_dict = {
        "username": user.username,
        "hashed_password": get_password_hash(user.password),
        "created_at": datetime.now().isoformat()
    }

    try:
        await db.users.insert_one(user_dict)
    except Exception:
        IN_MEMORY_USERS[user.username] = user_dict
    
    # Local Backup
    backup_data = user_dict.copy()
    del backup_data["hashed_password"] # Don't backup hashes locally for security
    local_backup("users_backup.json", backup_data)
    
    return {"message": "User created successfully"}

@app.post("/auth/login", response_model=Token)
async def login(user: User):
    try:
        db_user = await db.users.find_one({"username": user.username})
    except Exception:
        db_user = IN_MEMORY_USERS.get(user.username)

    if not db_user or not verify_password(user.password, db_user["hashed_password"]):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    
    token = create_access_token({"sub": user.username})
    return {"access_token": token, "token_type": "bearer"}

@app.get("/history")
async def get_history(username: str):
    try:
        # Check if DB is responsive by timing out quickly
        cursor = db.history.find({"username": username}).sort("timestamp", -1)
        history = await asyncio.wait_for(cursor.to_list(length=20), timeout=1.0)
        for h in history:
            h["id"] = str(h["_id"])
            del h["_id"]
        return history
    except Exception as e:
        print(f"DB HISTORY FETCH FAILED: {e}, falling back to in-memory")
        # Return in-memory history, ensuring no ObjectIds are present
        results = [h for h in IN_MEMORY_HISTORY if h.get("username") == username][:20]
        for res in results:
            if "_id" in res:
                del res["_id"]
        return results

@app.get("/")
async def root():
    return {"message": "OPSMIND AI Backend Active"}

async def format_and_save_pipeline_response(result: Dict[str, Any], username: str) -> PipelineResponse:
    # Robust conversion of result dict to Pydantic models
    def safe_float(v, default=0.0):
        if v is None: return default
        if isinstance(v, (int, float)): return float(v)
        try:
            # Handle strings like "80%", "0.8", "High"
            s = str(v).replace('%', '').strip()
            if s.lower() == 'high': return 0.9
            if s.lower() == 'medium': return 0.5
            if s.lower() == 'low': return 0.2
            return float(s)
        except:
            return default

    def safe_metric(m):
        if not isinstance(m, dict): return MetricState(risk_score=0.0, delivery_eta="N/A", inventory_level=0, cost_efficiency=0.0)
        return MetricState(
            risk_score=safe_float(m.get('risk_score', 0.0)),
            delivery_eta=str(m.get('delivery_eta', "N/A")),
            inventory_level=int(safe_float(m.get('inventory_level', 0))),
            cost_efficiency=safe_float(m.get('cost_efficiency', 0.0))
        )

    response = PipelineResponse(
        session_id=f"session_{int(datetime.now().timestamp())}",
        metrics_before=safe_metric(result.get('metrics_before')),
        metrics_after=safe_metric(result.get('metrics_after')) if result.get('metrics_after') else None,
        insights=[Insight(
            title=str(i.get('title', 'Insight')),
            description=str(i.get('description', '')),
            operational_meaning=str(i.get('operational_meaning', '')),
            affected_business_area=str(i.get('affected_business_area', '')),
            confidence=safe_float(i.get('confidence', 0.0)),
            category=str(i.get('category', 'General')),
            evidence=list(i.get('evidence', []))
        ) for i in result.get('insights', []) if isinstance(i, dict)],
        contradictions=[Contradiction(
            source_a=str(c.get('source_a', '')),
            source_b=str(c.get('source_b', '')),
            conflict=str(c.get('conflict', '')),
            resolution_logic=str(c.get('resolution_logic', c.get('resolution', ''))),
            final_decision=str(c.get('final_decision', '')),
            credibility_score=safe_float(c.get('credibility_score', 0.0))
        ) for c in result.get('contradictions', []) if isinstance(c, dict)],
        impact_analysis=str(result.get('impact', "Analysis complete.")),
        plan=[ActionItem(
            title=str(a.get('title', 'Action')),
            description=str(a.get('description', '')),
            urgency=str(a.get('urgency', 'Medium')),
            cost=str(a.get('cost', 'N/A')),
            owner=str(a.get('owner', 'Operations')),
            deadline=str(a.get('deadline', 'TBD')),
            dependency=str(a.get('dependency', 'None')),
            success_probability=safe_float(a.get('success_probability', 0.9)),
            feasibility=safe_float(a.get('feasibility', 0.0)),
            impact_score=safe_float(a.get('impact_score', 0.0)),
            risk_reduction=safe_float(a.get('risk_reduction', 0.0)),
            status=str(a.get('status', 'Pending')),
            tool=str(a.get('tool', 'Manual'))
        ) for a in result.get('plan', []) if isinstance(a, dict)],
        traces=[AgentTrace(
            agent=str(t.get('agent', 'Unknown')),
            thought=str(t.get('thought', '')),
            evidence=list(t.get('evidence', [])),
            confidence=safe_float(t.get('confidence', 0.0)),
            decision_logic=str(t.get('decision_logic', ''))
        ) for t in result.get('traces', []) if isinstance(t, dict)],
        logs=[AgentLog(
            agent=str(l.get('agent', 'System')),
            message=str(l.get('message', '')),
            timestamp=str(l.get('timestamp', '')),
            status=str(l.get('status', 'info'))
        ) for l in result.get('logs', []) if isinstance(l, dict)],
        workplan=list(result.get('workplan', [])) if isinstance(result.get('workplan'), list) else [],
        constraint_results=list(result.get('constraint_results', [])) if isinstance(result.get('constraint_results'), list) else [],
        final_state={
            "system_status": "Restored",
            "risk_level": "Mitigated",
            "recovery_status": "Success",
            "operational_health": safe_float(result.get('operational_health', 0.94))
        }
    )
    
    # Save to history
    try:
        # Safe serialization for MongoDB/Local Backup
        def json_serialize(obj):
            if isinstance(obj, datetime): return obj.isoformat()
            return str(obj)
            
        dumped_data = response.model_dump()
        history_entry = json.loads(json.dumps(dumped_data, default=json_serialize))
        history_entry["username"] = username
        history_entry["timestamp"] = datetime.now().isoformat()
        
        try:
            await db.history.insert_one(history_entry)
        except Exception:
            IN_MEMORY_HISTORY.insert(0, history_entry)
        local_backup("history_backup.json", history_entry)
    except Exception as save_err:
        print(f"SAVE ERROR: {save_err}")
        # Don't fail the request if history save fails
        
    return response

@app.post("/pipeline/process", response_model=PipelineResponse)
async def process_pipeline(data: Dict[str, Any]):
    try:
        username = data.get("username", "anonymous")
        print(f"DEBUG: Received pipeline request from {username}")
        result = await run_ops_pipeline(data)
        return await format_and_save_pipeline_response(result, username)
    except Exception as e:
        print(f"PIPELINE ERROR: {e}")
        import traceback
        traceback.print_exc()
        raise HTTPException(status_code=500, detail=str(e))

@app.websocket("/pipeline/stream")
async def stream_pipeline(websocket: WebSocket):
    await websocket.accept()
    try:
        data = await websocket.receive_json()
        username = data.get("username", "anonymous")
        print(f"DEBUG: Received websocket pipeline request from {username}")
        
        app_graph = create_ops_graph()
        initial_state = {
            "input_data": data,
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
        
        sent_logs = 0
        final_state = initial_state
        
        async for output in app_graph.astream(initial_state):
            for node_name, state in output.items():
                final_state = state
                logs = state.get("logs", [])
                
                while sent_logs < len(logs):
                    log = logs[sent_logs]
                    await websocket.send_json({
                        "type": "log",
                        "agent": log.get("agent", "System"),
                        "message": log.get("message", ""),
                        "status": log.get("status", "info")
                    })
                    sent_logs += 1
                    
        # Calculate final health score as in run_ops_pipeline
        final_state["operational_health"] = 0.94
        metrics_after = final_state.get("metrics_after")
        if isinstance(metrics_after, dict):
            risk = metrics_after.get("risk_score", 0) or 0
            try:
                risk_float = float(str(risk).replace('%','').strip())
            except:
                risk_float = 0
            final_state["operational_health"] = max(0.0, min(1.0, 1.0 - (risk_float / 100.0)))
            
        response = await format_and_save_pipeline_response(final_state, username)
        
        response_data = json.loads(response.model_dump_json() if hasattr(response, 'model_dump_json') else json.dumps(response.model_dump()))
        
        await websocket.send_json({
            "type": "complete",
            "data": response_data
        })
        
    except WebSocketDisconnect:
        print("DEBUG: WebSocket disconnected")
    except Exception as e:
        print(f"PIPELINE STREAM ERROR: {e}")
        import traceback
        traceback.print_exc()
        try:
            await websocket.send_json({
                "type": "error",
                "message": str(e)
            })
        except:
            pass

@app.post("/chat")
async def chat_with_file(data: Dict[str, Any]):
    try:
        question = data.get("question")
        context = data.get("context", "")
        
        if not question:
            raise HTTPException(status_code=400, detail="Question is required")
            
        prompt = f"""You are the OPSMIND Operational Expert. 
        Answer the user's question based on the provided operational context and analysis results.
        
        CONTEXT:
        {str(context)[:8000]}
        
        QUESTION:
        {question}
        
        Provide a concise, expert answer."""
        
        response = call_llm(prompt)
        return {"answer": response}
    except Exception as e:
        print(f"CHAT ERROR: {e}")
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8080)
