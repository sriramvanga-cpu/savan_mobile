import asyncio
from typing import AsyncGenerator
from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect, status
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, Message, Agent
from app.infrastructure.security.auth import get_current_user, decode_token
from pydantic import BaseModel
from app.application.dto import MessageCreate, MessageResponse
from app.intelligence.companion import savaan_companion

router = APIRouter()

class ChatRequest(BaseModel):
    prompt: str
    conversation_id: str = None

async def simulate_reasoning_stream(prompt: str) -> AsyncGenerator[str, None]:
    """
    Simulates a streaming LLM response yielding words one by one.
    """
    response = (
        f"Understood. Initiating ambient analysis for '{prompt}'. "
        "Connecting project telemetry... Calibration sequence active. "
        "System indicates optimal state settings are applied."
    )
    for word in response.split(" "):
        yield f"{word} "
        await asyncio.sleep(0.12)  # Stream cadence delay

@router.post("/query", response_model=MessageResponse)
def post_query(
    msg_in: MessageCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    REST endpoint to submit a text utterance and get a structured mock response.
    """
    import uuid
    # Save user message
    user_msg = Message(
        id=f"msg_{uuid.uuid4().hex[:12]}",
        user_id=current_user.id,
        agent_id=msg_in.agent_id,
        sender_type="user",
        content=msg_in.content
    )
    db.add(user_msg)

    # Save assistant response
    assistant_id = f"msg_{uuid.uuid4().hex[:12]}"
    assistant_msg = Message(
        id=assistant_id,
        user_id=current_user.id,
        agent_id=msg_in.agent_id,
        sender_type="assistant",
        content="I have received your prompt. Telemetry logs compiled successfully.",
        reasoning="Checked system profile. Authenticated context variables. Verified user permissions."
    )
    db.add(assistant_msg)
    db.commit()
    db.refresh(assistant_msg)
    
    return assistant_msg

@router.get("/stream")
def stream_response(q: str, current_user: User = Depends(get_current_user)):
    """
    Server-Sent Events (SSE) streaming text generator.
    """
    return StreamingResponse(
        simulate_reasoning_stream(q),
        media_type="text/event-stream"
    )

# --- WEBSOCKETS FOR REALTIME SPEECH & TRANSCRIPTS ---

class ConnectionManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        self.active_connections.remove(websocket)

    async def send_personal_message(self, message: str, websocket: WebSocket):
        await websocket.send_text(message)

manager = ConnectionManager()

@router.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket, token: str = None, db: Session = Depends(get_db)):
    """
    Bi-directional WebSocket for continuous voice/text interaction.
    """
    # 1. Validate JWT Token from query parameters
    if not token:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return
        
    try:
        payload = decode_token(token)
        user_id = payload.get("sub")
    except Exception:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return

    await manager.connect(websocket)
    try:
        await websocket.send_json({
            "status": "connected",
            "message": "Savaan voice core channel active. Awaiting voice telemetry."
        })
        
        while True:
            # Await client packets (text transcripts or speech binary chunks)
            data = await websocket.receive_json()
            user_text = data.get("text", "")
            
            if user_text:
                # Echo and stream back responses
                await websocket.send_json({"event": "thinking"})
                await asyncio.sleep(0.5) # Thinking delay
                
                # Stream words back over WebSocket
                response = f"Simulated voice response to: {user_text}"
                words = response.split(" ")
                for word in words:
                    await websocket.send_json({
                        "event": "speaking",
                        "chunk": f"{word} "
                    })
                    await asyncio.sleep(0.1)
                
                await websocket.send_json({"event": "idle"})
            else:
                await websocket.send_json({
                    "event": "ignored",
                    "error": "Empty audio packet payload."
                })
                
    except WebSocketDisconnect:
        manager.disconnect(websocket)

@router.get("/brief", status_code=status.HTTP_200_OK)
async def get_good_morning_briefing(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Returns a customized good morning brief compiling calendar, tasks, and notifications.
    """
    return await savaan_companion.generate_good_morning_brief(db, current_user.id)

@router.post("/chat", status_code=status.HTTP_200_OK)
async def post_companion_chat(
    request: ChatRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Handles ambient intelligence processing, matching user prompt context, routing agents, and generating suggestions.
    """
    return await savaan_companion.process_user_interaction(
        db=db,
        user_id=current_user.id,
        prompt=request.prompt,
        conversation_id=request.conversation_id
    )
