import cv2
import numpy as np
import uvicorn
from fastapi import FastAPI, UploadFile, File
from fastapi.responses import JSONResponse
import io
from fire_detection import AdvancedFireDetector

app = FastAPI(title="Fire Detection API")

# Initialize global detector (loads dataset, YAML, and weights internally)
print("Initializing Fire Detector backend engine...")
detector = AdvancedFireDetector()
print("Backend Engine Ready!")

@app.post("/predict")
async def predict_fire(file: UploadFile = File(...)):
    # Read uploaded image bytes
    contents = await file.read()
    nparr = np.frombuffer(contents, np.uint8)
    frame = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

    if frame is None:
        return JSONResponse(status_code=400, content={"error": "Invalid image payload"})

    # Run YOLO Inference
    results = detector.model.predict(frame, conf=0.55, iou=0.4, verbose=False)
    
    max_score = 0
    max_conf = 0.0
    
    # Process detections using the 5-step advanced validation
    if len(results) > 0 and results[0].boxes is not None:
        boxes = results[0].boxes
        for i in range(len(boxes)):
            xyxy = boxes.xyxy[i].cpu().numpy()
            conf = float(boxes.conf[i].cpu().numpy())
            x1, y1, x2, y2 = map(int, xyxy)
            
            # Use Advanced Validation logic
            score, debug_dict, mean_b = detector.validate_fire_region(frame, x1, y1, x2, y2)
            
            # To cater to stateless single-frame HTTP requests, we'll bypass temporal checks (flicker)
            # and grant an automatic +1 score for motion bypass so it can trigger alarms based purely on 
            # solid visual evidence (HSV + Shape + Brightness) in a single image.
            score += 1 

            if score > max_score:
                max_score = score
                max_conf = conf

    # Translate the Python scoring logic back to Flutter's expected keys
    # Keys expected by flutter: 'high_fire', 'medium_fire', 'low_fire', 'no_fire'
    severity_key = "no_fire"
    confidence = 0.90 # Default high confidence for no fire
    
    if max_score >= 5:
        severity_key = "high_fire"
        confidence = max_conf
    elif max_score == 4:
        severity_key = "medium_fire"
        confidence = max_conf
    elif max_score == 3:
        severity_key = "low_fire"
        confidence = max_conf

    # Return exactly the schema Flutter originally output via TFLite
    return JSONResponse(content={
        "severityKey": severity_key,
        "confidence": confidence,
        "allScores": {
            "high_fire": max_conf if severity_key == "high_fire" else 0.0,
            "medium_fire": max_conf if severity_key == "medium_fire" else 0.0,
            "low_fire": max_conf if severity_key == "low_fire" else 0.0,
            "no_fire": 1.0 if severity_key == "no_fire" else 0.0
        }
    })

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
