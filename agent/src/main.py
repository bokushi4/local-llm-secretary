from fastapi import FastAPI
from pydantic import BaseModel
import os, httpx

OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")

app = FastAPI()

class ChatReq(BaseModel):
    model: str = "qwen3:8b"
    prompt: str

@app.get("/health")
def health():
    return {"ok": True, "ollama": OLLAMA_BASE_URL}

@app.post("/chat")
async def chat(req: ChatReq):
    # Ollama generate API
    payload = {"model": req.model, "prompt": req.prompt, "stream": False}
    async with httpx.AsyncClient(timeout=120) as client:
        r = await client.post(f"{OLLAMA_BASE_URL}/api/generate", json=payload)
        r.raise_for_status()
        data = r.json()
    return {"response": data.get("response", "")}
