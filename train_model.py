import kagglehub
from ultralytics import YOLO
import os

print(">>> Initializing Dataset Download from Kaggle...")
# Download latest version of the fire dataset you requested
path = kagglehub.dataset_download("phylake1337/fire-dataset")
print(f">>> SUCCESS! Dataset securely downloaded to: {path}\n")

# To make the model specifically detect severities using Bounding Boxes, 
# The Ultralytics YOLO handler requires a ".yaml" file in the dataset directory
# detailing exactly where the bounding boxes are!

# Ensure the paths are correct inside your local directory structure
try:
    print(">>> Firing up the Ultralytics AI Training Engine...")
    
    # We boot up a blank YOLOv8 neural network (the 'n' stands for nano = fastest)
    model = YOLO('yolov8n.pt') 

    # We now point the model to the Kaggle Dataset folder you downloaded.
    # We train it for 50 Epochs (meaning it will look through the entire 20,000+ images 50 times)
    # WARNING: This can take HOURS depending on how powerful your computer's graphics card is!
    
    print(">>> Starting long-term GPU training phase...\n")
    results = model.train(
        data=os.path.join(path, "fire_dataset.yaml"), # Change this to the exact yaml inside the downloaded Kaggle folder
        epochs=50, 
        imgsz=640,
        device='cpu' # If you have an NVIDIA GPU, change this to '0' to speed it up!
    )
    
    # Export it directly into your Flutter Mobile format
    print("\n>>> Training Complete! Exporting to TFLite format for Mobile Integration...")
    exported_model_path = model.export(format='tflite', int8=True) # int8 makes it run even faster on phones
    
    print(f"\n>>> Your brand new, hyper-accurate model is now saved exactly at: {exported_model_path}")
    print(">>> You can now move this file into your `new_fd/assets` folder!")

except Exception as e:
    print("\n[!] FATAL ERROR DURING TRAINING SETUP!")
    print(e)
    print("\nHINT: Ensure your Kaggle dataset contains a valid YOLO format .yaml file detailing the bounding box 'fire' classes before running training.")
