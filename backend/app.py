from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Input(BaseModel):
    text: str

DANGER_KEYWORDS = [
    "suicide","kill myself","no point", "die", "end it",
    "self harm","cut","jump","goodbye forever"
]

def detect_risk(text):
    t = text.lower()
    for w in DANGER_KEYWORDS:
        if w in t:
            return "high risk"
    if "sad" in t or "upset" in t or "tired" in t:
        return "moderate"
    return "no risk"

def generate_reply(risk,text):
    text = text.lower()

    if risk == "high risk":
        return (
            "I’m really glad you shared this. "
            "You matter and your safety is important. "
            "Please reach someone you trust right now. I care about you."
        )

    if risk == "moderate":
        return (
            "That sounds really heavy. I'm here with you. "
            "Do you want to tell me more about what’s hurting?"
        )

    if "alone" in text:
        return "Feeling alone hurts a lot. But right now, you are not alone. I am with you."
    if "stress" in text:
        return "Stress can overwhelm anyone. Let's take things one step at a time. You're doing your best."

    return "I'm here for you. Tell me more if you'd like."

@app.post("/analyze")
def analyze(input: Input):
    risk = detect_risk(input.text)
    reply = generate_reply(risk, input.text)

    return {
        "risk": risk,
        "reply": reply
    }
